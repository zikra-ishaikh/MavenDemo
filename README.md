# 0040: Web CI/CD Delivery Lab

A small static website that demonstrates a local delivery pipeline:

```text
Git push -> Jenkins checkout -> validate -> deploy on main -> Apache/Nginx serves the site
```

No Node.js packages or build step are needed. Jenkins checks the site files and copies `index.html`, `styles.css`, and `script.js` to the configured web root.

## 1. Open and inspect the project

In VS Code, choose **File > Open Folder...** and open:

```text
%USERPROFILE%\Desktop\0040
```

The site can be viewed directly by opening `index.html`. The CI/CD deployment below makes it available through a local HTTP server.

## 2. Install or choose a local web server

Use one local server, not both. Server locations below are examples; adjust them to match your installation.

### Apache with XAMPP

1. Install XAMPP and start **Apache** from the XAMPP Control Panel.
2. The usual document root is `C:\xampp\htdocs`.
3. The Jenkinsfile deploys to `C:\xampp\htdocs\0040` by default. Change `DEPLOY_DIR` in the Jenkinsfile if your XAMPP directory differs.
4. Open `http://localhost/0040/` after a successful deployment.

Apache will serve the files from the `0040` subfolder automatically. You do not need a separate virtual host for this example.

### Nginx for Windows

1. Download and unpack Nginx. The example below assumes it is in `C:\nginx`.
2. Create `C:\nginx\html\0040` and update `DEPLOY_DIR` in the Jenkinsfile to that path.
3. In `C:\nginx\conf\nginx.conf`, set the server block's root to the parent folder:

```nginx
server {
    listen 80;
    server_name localhost;
    root C:/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

4. Start Nginx from its folder with `start nginx`, then visit `http://localhost/0040/`.
5. After changing its configuration, reload Nginx with `nginx -s reload` from the Nginx folder.

If another application already uses port 80, configure the local server to use a free port and include it in the URL, for example `http://localhost:8080/0040/`.

## 3. Put the project in Git

Install Git for Windows if needed. Open PowerShell in the project folder and run:

```powershell
git init
git add .
git commit -m "Initial 0040 delivery lab"
git branch -M main
git remote add origin https://github.com/YOUR-USER/0040.git
git push -u origin main
```

Create an empty repository on your Git hosting service first, then replace the example remote URL. For a private repository, configure access in Jenkins credentials; do not put passwords or access tokens in this project.

## 4. Set up Jenkins

1. Install a supported Java runtime and Jenkins for Windows, following the official Jenkins installation instructions.
2. Make sure Jenkins can run a Windows agent with Git for Windows and Windows PowerShell available on `PATH`. This project's pipeline uses `powershell.exe` and `bat` steps.
3. In Jenkins, install/enable the **Pipeline** and **Git** plugins if they are not already present.
4. Add repository credentials in **Manage Jenkins > Credentials** if your repository is private.
5. Create a **Multibranch Pipeline** job. Under its branch source, select your Git provider or enter the repository URL and credentials. Save, then use **Scan Multibranch Pipeline Now** if Jenkins does not scan automatically.
6. Jenkins finds the `Jenkinsfile` in the repository and runs the pipeline for each discovered branch. The deploy stage runs only for the branch named `main`.

For automatic builds after a push, configure a webhook in your Git host to reach Jenkins and enable the matching webhook integration/plugin. For a Jenkins instance reachable only on your own computer, use **Scan Multibranch Pipeline Now** or configure periodic branch scanning instead; a remote Git host generally cannot call `localhost` on your machine.

## 5. Allow Jenkins to deploy locally

The Windows account running the Jenkins service must be able to create and write files in the chosen deployment directory. For example, grant that account write permission to `C:\xampp\htdocs\0040` (or your selected web root). Keep the permission limited to this site directory; do not run the whole Jenkins service as Administrator just to deploy.

Update `DEPLOY_DIR` near the top of the Jenkinsfile before committing if your web root is somewhere else. The pipeline does not install services, change server configuration, or restart Apache/Nginx.

## 6. Run and verify

From the project directory, validate the files locally:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\validate.ps1
```

Then commit and push a small change:

```powershell
git add .
git commit -m "Update delivery lab"
git push
```

In Jenkins, open the build and confirm **Checkout** and **Validate** succeed. On `main`, also confirm **Deploy to local web root** succeeds. Visit `http://localhost/0040/` (or your configured port) to see the deployed site.

## What the pipeline does

- `Jenkinsfile` checks out the selected Git branch and runs the PowerShell validation script.
- `validate.ps1` verifies the three site files and the HTML doctype.
- On `main` only, `deploy.ps1` copies those three files to `DEPLOY_DIR`.
- Apache or Nginx serves the copied files over HTTP.

The deploy script intentionally does not delete files from the destination and does not copy repository metadata or Jenkins files.
