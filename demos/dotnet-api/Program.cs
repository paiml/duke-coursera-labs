var app = WebApplication.CreateBuilder(args).Build();
app.MapGet("/", () => "hello from .NET");
app.MapGet("/hello/{name}", (string name, ILogger<Program> log) =>
{
    log.LogInformation("greeting {Name}", name);
    return $"hello {name}";
});
app.Run();
