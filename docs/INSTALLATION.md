# Installation and reproduction

## Tested environment

Windows, XAMPP (Apache 2.4.58, PHP 8.1.25, MariaDB), Node.js 26.15.1, npm 11.21.3, Git, Chrome, mkcert 1.4.4 and AI Connect WordPress plugin 0.2.1. These describe the historical local test environment, not recommended production versions. Use maintained components for production.

## 1. Build the pinned SDK

In CMD:

```cmd
cd /d C:\Projects
git clone https://github.com/tensorpass/aiconnect.git
cd aiconnect
git checkout f45c26b18851b5b1c964292af4ea6dba6c3e4baa
npm ci
npm run build
```

If the folder already exists, do not clone again. Check the pinned revision and consult the repository's README for prerequisite changes; npm ci assumes the committed lockfile exists.

The packaging script is `integrations/wordpress/scripts/package.sh`. In Bash with zip available, run it from the repository root after the build. In the original Windows workflow its copy stage succeeded, but zip was unavailable. The following PowerShell commands reproduce its asset-copy and archive steps explicitly; run from the SDK root:

```powershell
$built = 'packages/elements/dist'
$assets = 'integrations/wordpress/aiconnect/assets'
$dist = 'integrations/wordpress/dist'
$names = @(
  'aiconnect-elements.js', 'aiconnect-elements.js.map',
  'aiconnect-mcp.js', 'aiconnect-pdf.js',
  'aiconnect-pcm-worklet.js', 'aiconnect-callback.js'
)
foreach ($name in $names) {
    if (-not (Test-Path (Join-Path $built $name) -PathType Leaf)) {
        throw "Missing build output: $name"
    }
}
New-Item -ItemType Directory -Force -Path $assets,$dist | Out-Null
foreach ($name in $names) {
    Copy-Item (Join-Path $built $name) $assets -Force
}
Compress-Archive -Path 'integrations/wordpress/aiconnect' -DestinationPath "$dist/aiconnect.zip" -Force
```

Verify the ZIP contains the top-level aiconnect folder, plugin PHP files, sign-in.html and copied assets.

## 2. Configure local WordPress

Install a fresh WordPress instance in `C:\xampp\htdocs\tensorpass` using a dedicated local database and your own admin credentials. Start Apache and MariaDB. Add a local hosts entry `127.0.0.1 tensorpass.local` (administrator privileges needed). Ensure the existing Apache configuration includes virtual hosts and SSL, with listeners on ports 80 and 443. Back up config files before editing.

Use mkcert on your own development computer, not a public server. Install it from its official distribution, then in CMD run:

```cmd
mkcert -install
mkdir C:\xampp\apache\conf\ssl\tensorpass
cd /d C:\xampp\apache\conf\ssl\tensorpass
mkcert -cert-file tensorpass.local.pem -key-file tensorpass.local-key.pem tensorpass.local
```

Add an HTTPS virtual host to the loaded Apache virtual-host configuration (adapt the document root if needed):

```apache
<VirtualHost *:443>
    ServerName tensorpass.local
    DocumentRoot "C:/xampp/htdocs/tensorpass"
    SSLEngine on
    SSLCertificateFile "C:/xampp/apache/conf/ssl/tensorpass/tensorpass.local.pem"
    SSLCertificateKeyFile "C:/xampp/apache/conf/ssl/tensorpass/tensorpass.local-key.pem"
    <Directory "C:/xampp/htdocs/tensorpass">
        AllowOverride All
        Require local
    </Directory>
</VirtualHost>
```

Keep access local. Configure the corresponding port-80 host to serve or redirect to HTTPS. Avoid duplicate virtual hosts/listeners. Test with `C:\xampp\apache\bin\httpd.exe -t`, inspect vhosts with `httpd.exe -S`, and restart Apache from XAMPP. Confirm the host resolves to the intended site. Never share mkcert CA keys or site private keys.

After HTTPS is working, set the local WordPress Address and Site Address to https://tensorpass.local (or set WP_HOME and WP_SITEURL in your local wp-config.php). Use a non-Plain permalink setting such as Post name; verify /wp-json/ loads.

## 3. Activate plugin and populate knowledge base

Upload the built ZIP using WordPress Plugins > Add
Plugin > Upload Plugin, or extract only the aiconnect
plugin folder into wp-content/plugins.

Activate AI Connect.

Create and publish AI Knowledge Assistant with
slug ai-assistant.

Add the AI Connect Chat Gutenberg block and select
inline display. Set the title and placeholder
as appropriate.

Publish the five fictional knowledge base pages:

- About Us
- Our Services
- Support Policy
- Technical Documentation
- Frequently Asked Questions

Create two separate restricted test pages:

- Internal Draft Test - Set status to Draft.
- Internal Private Test - Set visibility to Private.

Do not publish either restricted fixture as a
public page.

These restricted pages are used to validate
MCP content access protection.

Refer to [example knowledge base](../examples/knowledge-base.md)
for the sample content.

## 4. Connect OpenRouter

Open the HTTPS assistant page. In DevTools confirm window.isSecureContext is true and typeof window.crypto.subtle is "object". Select Sign in with OpenRouter and authorize only the trusted local callback for your own app. In the original test the OAuth key had a 30-day expiry and a $0.10 credit limit; zero limit had blocked requests. A spending limit does not buy credits or guarantee free usage. No credit purchase was made during setup. The model selector showed auto, which is not necessarily free-only. Check provider balance and usage, and use a free model if supported and required. No shared API key is needed in this repo.

## 5. Run API validation

Find the actual published Support Policy, draft and private page IDs in WordPress admin edit URLs; IDs differ on fresh installations. For the original site, they were 18, 24 and 26 respectively. From the demo root in PowerShell:

```powershell
.\tests\mcp-validation.ps1 -PublishedId 18 -DraftId 24 -PrivateId 26 -LocalDevRevocationBestEffort
```

Review the script before running. If execution policy blocks it, use your approved local script policy; do not globally weaken security. The optional switch addresses missing revocation data on the local mkcert host only. The script uses curl.exe, anonymous requests and checks the JSON-RPC/tool responses; no OpenRouter key is involved. On fresh installations substitute the IDs. The five automated checks correspond to TC-10 through TC-14. Record their output independently of the manual screenshot results.
