using System.IO.Compression;
using System.Text.Json;
using Microsoft.AspNetCore.Mvc;

namespace RacerUI.Controllers
{
    /// <summary>
    /// Self-update driven by the React app at startup. GET api/update/check
    /// asks GitHub for the latest release; when it is newer than the installed
    /// version the update zip is downloaded and extracted under %TEMP% and
    /// setup.exe is started - it waits for the app to exit, copies the payload
    /// over the install dir and restarts RacerUI.exe. React then POSTs
    /// /api/quit, closing the server and the Tauri shell.
    /// </summary>
    public class UpdateController : BaseController
    {
        private const string LatestReleaseUrl =
            "https://api.github.com/repos/markentingh/RacerUI/releases/latest";

        private static readonly HttpClient Http = new();

        [HttpGet("api/update/check")]
        public async Task<IActionResult> Check()
        {
            try
            {
                using var request = new HttpRequestMessage(HttpMethod.Get, LatestReleaseUrl);
                request.Headers.UserAgent.ParseAdd("RacerUI");
                using var response = await Http.SendAsync(request);
                if (!response.IsSuccessStatusCode)
                {
                    return Ok(new { updateAvailable = false });
                }

                using var release = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
                var tag = release.RootElement.GetProperty("tag_name").GetString() ?? "";
                if (!IsNewer(tag, App.Config.Version))
                {
                    return Ok(new { updateAvailable = false });
                }

                var assetUrl = release.RootElement.GetProperty("assets")
                    .EnumerateArray()
                    .Where(a => (a.GetProperty("name").GetString() ?? "").EndsWith(".zip"))
                    .Select(a => a.GetProperty("browser_download_url").GetString())
                    .FirstOrDefault();
                if (assetUrl == null)
                {
                    return Ok(new { updateAvailable = false });
                }

                var dest = Path.Combine(Path.GetTempPath(), $"racerui-update-{tag}");
                if (Directory.Exists(dest)) Directory.Delete(dest, recursive: true);
                Directory.CreateDirectory(dest);

                var zipPath = Path.Combine(dest, "update.zip");
                using (var asset = await Http.GetAsync(assetUrl))
                {
                    asset.EnsureSuccessStatusCode();
                    await using var file = System.IO.File.Create(zipPath);
                    await asset.Content.CopyToAsync(file);
                }
                var payloadDir = Path.Combine(dest, "payload");
                ZipFile.ExtractToDirectory(zipPath, payloadDir);

                var setupExe = Path.Combine(payloadDir, "setup.exe");
                if (!System.IO.File.Exists(setupExe))
                {
                    return Ok(new { updateAvailable = false });
                }
                // setup.exe waits for RacerUI + RacerUIServer to exit, copies
                // the payload over the install dir and restarts RacerUI.exe.
                System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo
                {
                    FileName = setupExe,
                    WorkingDirectory = payloadDir,
                    UseShellExecute = true
                });
                return Ok(new { updateAvailable = true, tag });
            }
            catch (Exception)
            {
                // never break the app on an update check failure
                return Ok(new { updateAvailable = false });
            }
        }

        private static bool IsNewer(string tag, string current)
        {
            if (!Version.TryParse(tag.TrimStart('v', 'V'), out var latest)) return false;
            if (!Version.TryParse(current.TrimStart('v', 'V'), out var installed)) return true;
            return latest > installed;
        }
    }
}
