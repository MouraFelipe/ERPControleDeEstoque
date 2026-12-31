using System.Diagnostics;
using ApiControleEstoque.Repository;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll",
        builder =>
        {
            builder.AllowAnyOrigin()
                   .AllowAnyMethod()
                   .AllowAnyHeader();
        });
});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

//app.UseHttpsRedirection();

app.UseCors("AllowAll");

app.UseAuthorization();

// Serve o Flutter Web (build gerado em /wwwroot pelo script gerar-exe.bat)
// e cai pro index.html em qualquer rota que não seja da API, pro
// roteamento do Flutter (go_router) funcionar ao recarregar a página.
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapControllers();

app.MapFallbackToFile("index.html");

const string url = "http://0.0.0.0:5010";
const string localUrl = "http://localhost:5010";

// Só abre o navegador sozinho quando rodando como o .exe publicado
// (ambiente "Production"), nunca durante "dotnet run" no dia a dia.
if (app.Environment.IsProduction())
{
    app.Lifetime.ApplicationStarted.Register(() =>
    {
        try
        {
            Process.Start(new ProcessStartInfo(localUrl) { UseShellExecute = true });
        }
        catch
        {
            // Se não conseguir abrir sozinho, o usuário abre http://localhost:5010 na mão.
        }
    });
}

try
{
    await BancoRepository.AtualizarAsync(app.Configuration.GetConnectionString("DefaultConnection") ?? "");
}
catch (Exception ex)
{
    // Banco fora do ar não impede o sistema de abrir, como antes.
    app.Logger.LogError(ex, "Não foi possível conferir o banco ao iniciar.");
}

app.Run(url);
