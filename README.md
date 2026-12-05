# Digital Asset Manager for Cloudron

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

## Optional S3 Offload plugin

The package includes the [S3 Offload plugin](https://github.com/saikarthikp9/resourcespace-s3-offload), disabled by default. An administrator can activate it under **Admin → System → Plugins**, configure a private versioned S3 bucket, and enable offloading. ResourceSpace's scheduled maintenance runs every 15 minutes and invokes the plugin worker when enabled. Retrieved files are staged in `/app/data/s3-offload-stage` by default so they survive app restarts. An existing custom `$s3_offload_stage_dir` setting takes precedence.

S3 Offload removes a local original only after verifying the configured S3 copies. With one bucket, only one offloaded copy remains. Keep independent backups. Its connection test checks reachability, not versioning, write permissions, or Object Lock. See the [plugin documentation](https://github.com/saikarthikp9/resourcespace-s3-offload) for setup, IAM permissions, migration, and recovery.

## Backup and updates

Use Cloudron backups to protect the app database and `/app/data`, and test restoring them. Back up offloaded S3 objects independently and retain the database receipts and S3 manifests needed for recovery. Before an upgrade, verify a backup and test the upgrade on a restored copy. Follow the [ResourceSpace upgrade guide](https://www.resourcespace.com/knowledge-base/systemadmin/upgrading) for upstream changes.

## Build and release

The Dockerfile pins ResourceSpace and a versioned S3 Offload release archive, including a SHA-256 checksum. To update the plugin, update `S3_OFFLOAD_VERSION` and `S3_OFFLOAD_SHA256` together after testing the new release.

The manual GitHub Actions workflow builds an AMD64 image, runs LDAP checks, and pushes an image tagged with the app version to GitHub Container Registry. A community release requires a publicly pullable image and a publicly hosted catalog.

To run the same LDAP checks locally, build the image and run the tests inside it. The tests use stub LDAP functions and need the patched ResourceSpace files in the image; running them with the host's PHP can conflict with its LDAP extension.

```sh
docker build --platform linux/amd64 -t resourcespace-cloudron:test .
bash tests/run-ldap.sh resourcespace-cloudron:test
```

Create and verify a testing entry with the Cloudron CLI:

```sh
cloudron versions add --image <public-image-reference> --state testing
cloudron versions verify
```

Test a fresh installation and upgrade from the catalog, including login, permissions, uploads, downloads, email, scheduled maintenance, backup and restore. Promote a validated version to published and set the catalog's `stable` flag when ready. See [Cloudron publishing](https://docs.cloudron.io/packaging/publishing/) and [ResourceSpace scheduled tasks](https://www.resourcespace.com/knowledge-base/systemadmin/cron).

## License

Original packaging code is available under the [MIT License](LICENSE). ResourceSpace and excerpts in the LDAP patch are subject to the [ResourceSpace license](licenses/RESOURCESPACE.txt), including its trademark conditions. The S3 Offload plugin and other bundled components have their own licenses.
