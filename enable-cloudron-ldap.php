<?php
// Cloudron provisions LDAP only for installations created with user management.
foreach (['CLOUDRON_LDAP_URL', 'CLOUDRON_LDAP_USERS_BASE_DN', 'CLOUDRON_LDAP_BIND_DN', 'CLOUDRON_LDAP_BIND_PASSWORD'] as $name) {
    if (!getenv($name)) {
        fwrite(STDERR, "Missing required Cloudron LDAP configuration: {$name}\n");
        exit(1);
    }
}

require '/app/code/include/boot.php';
if (!is_plugin_activated('simpleldap') && !activate_plugin('simpleldap')) {
    fwrite(STDERR, "Could not activate the ResourceSpace LDAP plugin.\n");
    exit(1);
}
