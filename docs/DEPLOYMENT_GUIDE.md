# Deployment Quickstart — do this with enough buffer before the viva

## Fastest path: Render (free, no student verification needed, works tonight)

1. **Database**: Create a free SQL Server instance on **Railway** (railway.app) — add the
   "SQL Server" plugin to a new project. Copy the connection string it gives you.
   (Alternative: freemssqlserver.com if Railway's free tier is unavailable.)

2. Open SSMS, connect to that Railway SQL Server using the credentials it gave you, and run
   `database/HiSUP_DB_Script.sql` followed by the scripts in `database/security/`.

3. **Web app**: Push your code to GitHub (see commit plan below), then create a free account
   on **Render** (render.com) → New → Web Service → connect your GitHub repo.
   - Build command: `dotnet publish src/HiSUP/HiSUP.csproj -c Release -o out`
   - Start command: `dotnet out/HiSUP.dll`
   - Add an environment variable `ConnectionStrings__HiSUP_DB` with your Railway connection string
     (double underscore — that's how ASP.NET Core reads nested config from env vars)

4. Render gives you a public `https://hisup-yourname.onrender.com` URL automatically.

## If you have time: Azure (recommended by the brief, more "proper" for the viva)

1. Sign up at azure.microsoft.com/free/students with your HITEC email ($100 credit).
2. Create an **Azure SQL Database** (free tier, 32GB).
3. Create an **Azure App Service** (Free F1 tier).
4. In Visual Studio: right-click the HiSUP project → Publish → Azure App Service → follow the wizard.
5. In the Azure Portal → App Service → Configuration → Application Settings, add:
   `ConnectionStrings__HiSUP_DB` = your Azure SQL connection string.
   **Never put this in a file you commit to GitHub.**

## Either way — before the viva
- [ ] Visit your live URL from your phone (not the same network) to confirm it's truly public
- [ ] Confirm the production DB has the same schema + seed data as your local one
- [ ] Re-run `database/security/01_roles_and_permissions.sql` against the cloud DB — roles
      don't migrate automatically with a schema script if you used a GUI export tool
