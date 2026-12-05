<?php
// Run with php -n -d extension=mbstring.so so LDAP can be stubbed.
function ldap_connect() {}
function debug($message) {}
function rs_password_hash($password) { return 'test-hash'; }
function simpleldap_authenticate($username, $password)
{
    return ['email' => 'alice@example.test', 'phone' => '', 'displayname' => 'Alice', 'group' => '', 'memberof' => []];
}
function ps_query($sql, $params = [])
{
    global $origin, $updates;
    if (str_starts_with($sql, 'SELECT ref, approved')) {
        return [['ref' => 123, 'approved' => 1, 'account_expires' => '', 'origin' => $origin]];
    }
    if (str_starts_with($sql, 'select * from simpleldap_groupmap')) {
        return [];
    }
    if (str_starts_with($sql, 'update user set')) {
        $updates++;
        return [];
    }
    throw new RuntimeException('Unexpected query');
}
putenv('CLOUDRON_LDAP_URL=ldap://directory');
putenv('CLOUDRON_LDAP_USERS_BASE_DN=ou=users,dc=cloudron');
$simpleldap = [];
$lang = [];
$hook = file_get_contents('/app/code/plugins/simpleldap/hooks/all.php');
$hook = preg_replace('/^<\\?php\\s*/', '', $hook);
$hook = preg_replace('~include_once __DIR__ .*?;~', '', $hook, 1);
eval($hook);
foreach ([['local', false, 0], ['simpleldap', true, 1]] as [$origin, $expected, $expected_updates]) {
    $updates = 0;
    $result = HookSimpleldapAllExternalauth('alice', 'password');
    if ($result !== $expected || $updates !== $expected_updates) {
        fwrite(STDERR, "Account collision check failed: {$origin}\n");
        exit(1);
    }
    echo "Account origin {$origin}: PASS\n";
}
