# Getting started

Sign in with your Cloudron username and password. New directory users are
initially assigned to a restricted ResourceSpace group; a ResourceSpace
administrator can change their permissions.

The package also creates a local `admin` account for recovery. In the Cloudron
app terminal, read `/app/data/initial-admin-password`, sign in as `admin`,
change its password in ResourceSpace, then remove the password file.

ResourceSpace and Cloudron manage permissions separately. Review the
ResourceSpace group assigned to each user before granting access to assets.

The bundled S3 Offload plugin is optional. Activate it under Admin → System →
Plugins and configure your own S3 bucket before use. Maintain independent
backups of archived originals.
