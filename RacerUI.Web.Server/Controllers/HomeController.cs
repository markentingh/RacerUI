using Microsoft.AspNetCore.Mvc;

namespace RacerUI.Controllers
{
    public class HomeController : BaseController
    {
        // POST-only: the React SPA serves GET / itself via the static-file
        // fallback. /account/login is the alias the SPA posts to.
        [HttpPost("/")]
        [HttpPost("/account/login")]
        public IActionResult Login()
        {
            var username = Request.Form["username"];
            var password = Request.Form["password"];
            if (!string.IsNullOrEmpty(username) && !string.IsNullOrEmpty(password)
                && username == App.Config.Admin.Username && password == App.Config.Admin.Pass)
            {
                HttpContext.Session.SetString("admin", "1");
                SetAuthCookie(HttpContext);
                return Redirect("/dashboard");
            }
            return Unauthorized();
        }

        // Quit the app - the Tauri shell watches the sidecar and exits when
        // it dies. Exited on a delayed task so the HTTP response completes.
        [HttpPost("api/quit")]
        public IActionResult Quit()
        {
            _ = Task.Run(async () =>
            {
                await Task.Delay(200);
                System.Environment.Exit(0);
            });
            return Ok();
        }
    }
}
