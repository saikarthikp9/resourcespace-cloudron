# Getting started

Sign in with your Cloudron username and password. New directory users are
initially assigned to a restricted ResourceSpace group; a ResourceSpace
administrator can change their permissions.

The package also creates a local `admin` account for recovery. In the Cloudron
app terminal, read `/app/data/initial-admin-password`, sign in as `admin`,
change its password in ResourceSpace, then remove the password file.

ResourceSpace and Cloudron manage permissions separately. Review the
ResourceSpace group assigned to each user before granting access to assets.

To install a custom plugin, use Cloudron's File Manager to upload and extract
its trusted release into `/app/data/plugins`. Check that the plugin folder
contains a YAML file with the same name, restart the app, and activate it under
Admin → System → Plugins. Follow the plugin's instructions for any separate
dependencies. Built-in plugin names are reserved.
