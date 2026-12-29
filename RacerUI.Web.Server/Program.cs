using Microsoft.AspNetCore.Hosting.Server.Features;
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.Extensions.FileProviders;
using RacerUI.SQL;
using RacerUI;
using RacerUI.Helpers;

// Initialize Dapper type handlers
DapperConfig.Initialize();

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        // Configure JSON serialization to be case-insensitive and ignore null values
        options.JsonSerializerOptions.PropertyNameCaseInsensitive = true;
        options.JsonSerializerOptions.DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull;
        options.JsonSerializerOptions.WriteIndented = true;
    });
builder.Services.AddDistributedMemoryCache();
builder.Services.AddMemoryCache();
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromDays(10);
    options.Cookie.HttpOnly = true;
    options.Cookie.Name = ".RacerUI";
    options.Cookie.IsEssential = true;
});

// Add CORS policy
builder.Services.AddCors(options =>
{
    options.AddPolicy("CorsPolicy", builder =>
    {
        builder
            .AllowAnyMethod()
            .AllowAnyHeader()
            .AllowCredentials()
            .SetIsOriginAllowed(_ => true);
    });
});

builder.Services.AddSignalR();

var app = builder.Build();

app.UseSession();
//app.UseHttpsRedirection();

//handle static files
var provider = new FileExtensionContentTypeProvider();

// Add static file mappings
provider.Mappings[".svg"] = "image/svg";
var options = new StaticFileOptions
{
    ContentTypeProvider = provider
};
app.UseStaticFiles(options);

//serve the compiled React client (published to <exedir>/client by publish.bat)
var clientPath = Path.Combine(AppContext.BaseDirectory, "client");
var clientOptions = Directory.Exists(clientPath)
    ? new StaticFileOptions
    {
        FileProvider = new PhysicalFileProvider(clientPath),
        ContentTypeProvider = provider,
        // index.html is the deployment manifest for hashed assets - always
        // revalidate it or a stale cache can pair new html with missing chunks
        OnPrepareResponse = ctx =>
        {
            if (ctx.File.Name == "index.html")
                ctx.Context.Response.Headers.CacheControl = "no-cache";
        }
    }
    : null;
if (clientOptions != null)
{
    app.UseStaticFiles(clientOptions);
}

app.UseRouting();
app.UseCors("CorsPolicy");
app.UseAuthorization();


//check if app is running in Docker Container
App.IsDocker = System.Environment.GetEnvironmentVariable("DOTNET_RUNNING_IN_CONTAINER") == "true";

switch (app.Environment.EnvironmentName.ToLower())
{
    case "production":
        App.Environment = RacerUI.Environment.production;
        break;
    case "staging":
        App.Environment = RacerUI.Environment.staging;
        break;
    default:
        App.Environment = RacerUI.Environment.development;
        break;
}

//load application-wide config
App.ConfigFilename = "config" +
    (App.IsDocker ? ".docker" : "") +
    (App.Environment == RacerUI.Environment.production ? ".prod" : "") + ".json";

//when RACERUI_DATA_DIR is set (Tauri/native install), config lives in the
//writable data dir - seed it from the exe folder on first run
var configPath = Path.Combine(App.DataPath, App.ConfigFilename);
if (!File.Exists(configPath))
{
    Directory.CreateDirectory(App.DataPath);
    var seedConfig = App.MapPath(App.ConfigFilename);
    if (File.Exists(seedConfig) && seedConfig != configPath)
    {
        File.Copy(seedConfig, configPath);
    }
}

var builtConfig = new ConfigurationBuilder()
                .AddJsonFile(configPath, optional: true)
                .AddEnvironmentVariables().Build();
builtConfig.Bind(App.Config);

//stamp install dir + version so the updater can find where the app lives.
//version.txt is staged next to the exe by publish.bat.
{
    var installDir = AppContext.BaseDirectory.TrimEnd('\\', '/');
    var versionFile = Path.Combine(installDir, "version.txt");
    var version = File.Exists(versionFile) ? File.ReadAllText(versionFile).Trim() : App.Version;
    if (App.Config.InstallDir != installDir || App.Config.Version != version)
    {
        App.Config.InstallDir = installDir;
        App.Config.Version = version;
        App.SaveConfig();
    }
}

//get LLM private keys
LLMs.Available[LLMs.Models.Qwen].PrivateKey = App.Config.LLM.Qwen.PrivateKey ?? "";
LLMs.Available[LLMs.Models.ChatGPT].PrivateKey = App.Config.LLM.ChatGPT.PrivateKey ?? "";
LLMs.Available[LLMs.Models.Gemini].PrivateKey = App.Config.LLM.Gemini.PrivateKey ?? "";
LLMs.Available[LLMs.Models.Claude].PrivateKey = App.Config.LLM.Claude.PrivateKey ?? "";

//load game info from database
var games = GamesRepository.GetAll();
foreach (var game in games)
{
    var gameInfo = App.Game(game.Name);
    if(gameInfo != null)
    {
        gameInfo.GamePath = game.Path;
        gameInfo.GameId = game.Id;
    }
}

//load car info from database
App.CarTypes = CarTypesRepository.GetAll().ToList();
App.CarStylings = CarStylingRepository.GetAll().ToList();
App.CarSpecializations = CarSpecializationsRepository.GetAll().ToList();

//load track info from database
App.TrackTypes = TrackTypesRepository.GetAll().ToList();

//map controllers
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

//map SignalR hubs
app.MapHub<RacerUI.SignalR.DashboardHub>("/dashboardhub");

//health probe - the Tauri host polls this to know when the server is ready
app.MapGet("/healthz", () => Results.Ok());

//any unmatched route is owned by the React SPA (React Router handles
///, /login, /dashboard/* client-side)
if (clientOptions != null)
{
    app.MapFallbackToFile("index.html", clientOptions);
}


app.Start();

//get IP addresses for running application
var server = app.Services.GetRequiredService<IServer>();
var addressFeature = server.Features.Get<IServerAddressesFeature>();
if (addressFeature != null)
{
    foreach (var address in addressFeature.Addresses)
    {
        Console.WriteLine($"Listening to {address}");
        App.Addresses.Add(address);
    }
}

app.WaitForShutdown();