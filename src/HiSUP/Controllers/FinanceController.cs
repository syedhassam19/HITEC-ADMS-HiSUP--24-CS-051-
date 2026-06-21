using Microsoft.AspNetCore.Mvc;
namespace HiSUP.Controllers;
public class FinanceController : Controller
{
    [HttpGet] public IActionResult Analytics() => View();
}
