using Microsoft.AspNetCore.Mvc;

namespace HiSUP.Controllers;

public class StudentController : Controller
{
    [HttpGet] public IActionResult Dashboard() => View();
    [HttpGet] public IActionResult Register() => View();
    [HttpGet] public IActionResult Transcript() => View();
    [HttpGet] public IActionResult Fees() => View();
}
