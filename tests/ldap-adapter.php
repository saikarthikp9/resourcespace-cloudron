<?php
const LDAP_ESCAPE_DN = 1; const LDAP_ESCAPE_FILTER = 2; const LDAP_OPT_NETWORK_TIMEOUT = 3; const LDAP_OPT_PROTOCOL_VERSION = 4; const LDAP_OPT_REFERRALS = 5;
$mode = 'valid'; $bindings = [];
function debug($message) {}
function ldap_escape($value, $ignore = '', $flags = 0) { return str_replace(['*','(',')'], ['\\2a','\\28','\\29'], $value); }
function ldap_set_option(...$args) { return true; }
function ldap_connect($url) { return true; }
function ldap_bind($connection, $dn, $password) { global $bindings, $mode; $bindings[] = $dn; if ($mode === 'bind-error') throw new ErrorException('LDAP unavailable'); return ($dn === 'service' && $password === 'service-secret') || ($dn === 'cn=uid-generated,ou=users,dc=cloudron' && $password === 'correct'); }
function ldap_search($connection, $base, $filter, $attributes) { global $mode; if ($mode === 'missing') return false; return (object) ['filter' => $filter]; }
function ldap_count_entries($connection, $result) { global $mode; return $mode === 'duplicate' ? 2 : 1; }
function ldap_first_entry($connection, $result) { return true; }
function ldap_get_dn($connection, $entry) { return 'cn=uid-generated,ou=users,dc=cloudron'; }
function ldap_get_entries($connection, $result) { return ['count'=>1, 0=>['displayname'=>['Test User'], 'mail'=>['test@example.test']]]; }
function ldap_unbind($connection) { return true; }
putenv('CLOUDRON_LDAP_BIND_DN=service'); putenv('CLOUDRON_LDAP_BIND_PASSWORD=service-secret');
$simpleldap = ['email_attribute'=>'mail','phone_attribute'=>'telephoneNumber','loginfield'=>'username','domain'=>'cloudron.invalid','basedn'=>'ou=users,dc=cloudron','ldapserver'=>'ldap://example.test:389','port'=>389,'ldapgroupfield'=>'memberof','emailsuffix'=>'cloudron.invalid','ldaptype'=>1,'ldap_encoding'=>''];
$lang = ['unknown'=>'unknown'];
require '/app/code/plugins/simpleldap/include/simpleldap_functions.php';
foreach ([['valid','correct',true],['valid','wrong',false],['duplicate','correct',false],['missing','correct',false],['bind-error','correct',false]] as [$mode,$password,$expected]) {
    $bindings=[]; $result=simpleldap_authenticate('alice',$password); $ok=(bool)$result === $expected;
    if ($expected) $ok = $ok && $result['email'] === 'test@example.test' && $bindings === ['service','cn=uid-generated,ou=users,dc=cloudron','service'];
    echo "$mode / ", ($password === 'correct' ? 'correct' : 'wrong'), ': ', $ok ? 'PASS' : 'FAIL', "\n";
    if (!$ok) exit(1);
}
