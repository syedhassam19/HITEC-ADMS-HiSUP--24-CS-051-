using Microsoft.AspNetCore.Mvc;
namespace HiSUP.Controllers;
public class LibraryController : Controller
{
    [HttpGet] public IActionResult Search() => View();
}
