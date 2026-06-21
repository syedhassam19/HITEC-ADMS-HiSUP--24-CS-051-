using Microsoft.EntityFrameworkCore;
using HiSUP.Data;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews();

builder.Services.AddDbContext<HiSUPContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("HiSUP_DB")));

// ASP.NET Core Identity — roles: Admin, Student, Faculty, Finance
builder.Services.AddAuthentication("Cookies").AddCookie("Cookies", options =>
{
    options.LoginPath = "/Account/Login";
});
builder.Services.AddAuthorization();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Student}/{action=Dashboard}/{id?}");

app.Run();
