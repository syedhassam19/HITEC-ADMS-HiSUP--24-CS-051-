using Microsoft.AspNetCore.Mvc;
namespace HiSUP.Controllers;
public class AdminController : Controller
{
    [HttpGet] public IActionResult AuditLog() => View();
}
