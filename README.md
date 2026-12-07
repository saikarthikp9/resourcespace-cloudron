# ResourceSpace for Cloudron

Powered by ResourceSpace. This is an independent community package.

A community package for [ResourceSpace](https://www.resourcespace.com/), a digital asset management application for organizing and sharing images, videos, documents, and other files. This package uses ResourceSpace 11.0 revision 30253 and requires Cloudron 10.0 or later.

## Install

Add the `CloudronVersions.json` URL using **Add custom app** in the Cloudron dashboard, or use:

```sh
cloudron install --versions-url https://raw.githubusercontent.com/saikarthikp9/resourcespace-cloudron/main/CloudronVersions.json
```

Cloudron provides the database, outgoing mail, persistent storage, HTTPS, and scheduled maintenance. Original files and previews are stored in `/app/data/filestore`. ResourceSpace checks permissions before serving files.

## First sign-in

With Cloudron user management enabled, sign in using your Cloudron username and password. A new directory user receives a separate ResourceSpace account ending in `.cloudron` and starts in the `Restricted User - Requests Managed` group. A ResourceSpace administrator can change the user's group. Existing local accounts are not matched by email, and duplicate email addresses prevent automatic account creation.

The package also creates a local `admin` account for recovery. Retrieve its initial password from `/app/data/initial-admin-password` in the Cloudron app terminal, sign in, change the password, and remove the password file. Cloudron LDAP provides shared credentials rather than automatic single sign-on.

If setup is interrupted, the package retries only when the configuration is empty and the database has no tables. Check the logs and `/run/resourcespace/setup-response.html` before attempting recovery.

## Install a custom plugin

1. Download a trusted plugin release compatible with this ResourceSpace version. In the Cloudron dashboard, open the app's **File Manager**, navigate to `/app/data/plugins`, upload the release archive, and extract it there.
2. Check that the extracted plugin is directly under `/app/data/plugins`: for example, `/app/data/plugins/example/example.yaml`. The folder and YAML file must have the same name. Move the folder if the archive contains an extra wrapper directory. Built-in plugin names are reserved and cannot be replaced by custom plugins.
3. Restart the app from the Cloudron dashboard. Sign in as a ResourceSpace administrator, open **Admin → System → Plugins**, activate the plugin, and configure its options as directed by its author.

Repeat the restart after adding or removing a plugin directory. Custom plugins persist in Cloudron's app data and backups. Plugin releases may contain separate runtime dependencies or need additional configuration; install those according to the plugin's own instructions. ResourceSpace maintenance runs every 15 minutes and invokes enabled plugin cron hooks.

## Backup and updates

Use Cloudron backups to protect the app database and `/app/data`, and test restoring them. Back up any external storage used by plugins separately. Before an upgrade, verify a backup and test the upgrade on a restored copy. Follow the [ResourceSpace upgrade guide](https://www.resourcespace.com/knowledge-base/systemadmin/upgrading) for upstream changes.

## Build and release

The Dockerfile pins the ResourceSpace revision. Custom plugins and their dependencies are installed separately by administrators.

To release, first commit the changes and release notes under `[Unreleased]` on the default branch. In GitHub, open **Actions → Release Cloudron package → Run workflow**, select the default branch, and choose:

- **Version increment:** `patch` (default), `minor`, or `major`. The workflow increments the highest version in `CloudronVersions.json`, including testing and revoked versions.
- **Cloudron catalog release state:** `published` (default) makes the release available to Cloudron; `testing` marks it unstable in the dashboard. Testing releases are installable and are not private.

The workflow builds an AMD64 image, runs plugin assembly and LDAP checks, pushes the tested image to GitHub Container Registry, and commits the manifest, changelog, and verified catalog to the default branch. The workflow summary records the version, immutable image digest, and selected state. It stops if the branch changes during the run; an image pushed before a later failure remains in GHCR. Retry from the current default branch after resolving the failure. A release does not directly update a Cloudron installation.

Once a testing release is validated, open **Actions → Promote Cloudron release → Run workflow** on the default branch and enter its exact version. This changes that catalog entry to `published` without rebuilding the image or changing its manifest. The workflow verifies the catalog and commits the change.

GitHub Actions needs repository contents and package write access, and branch protection must permit the Actions token to push the release commit. The GHCR package and the hosted catalog must be publicly readable for community installations. Cloudron checks the configured catalog URL for published updates; installation update settings control when an available update is applied. The workflow leaves the catalog's existing `stable` setting unchanged. Test a fresh installation and upgrade, including login, permissions, uploads, downloads, email, scheduled maintenance, and backup and restore. See [Cloudron publishing](https://docs.cloudron.io/packaging/publishing/) and [ResourceSpace scheduled tasks](https://www.resourcespace.com/knowledge-base/systemadmin/cron).

To run the checks locally:

```sh
docker build --platform linux/amd64 -t resourcespace-cloudron:test .
bash tests/plugins.sh
bash tests/run-ldap.sh resourcespace-cloudron:test
```

The LDAP tests use stub functions and the patched ResourceSpace files in the image; running them with the host's PHP can conflict with its LDAP extension.

## License

Original packaging code is available under the [MIT License](LICENSE). ResourceSpace and excerpts in the LDAP patch are subject to the [ResourceSpace license](licenses/RESOURCESPACE.txt), including its trademark conditions. Other bundled components have their own licenses.
