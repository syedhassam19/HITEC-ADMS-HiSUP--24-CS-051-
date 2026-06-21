using Microsoft.AspNetCore.Mvc;

namespace HiSUP.Controllers;

public class AccountController : Controller
{
    [HttpGet]
    public IActionResult Login() => View();

    [HttpPost]
    public IActionResult Login(string username, string password)
    {
        // Real implementation: validate against UserAccounts (ASP.NET Core Identity store),
        // set sp_set_session_context('CurrentStudentID', ...) for RLS, then redirect by role.
        return RedirectToAction("Dashboard", "Student");
    }
}
