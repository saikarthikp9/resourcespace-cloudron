<?php
$db = new mysqli(getenv('CLOUDRON_MYSQL_HOST'), getenv('CLOUDRON_MYSQL_USERNAME'), getenv('CLOUDRON_MYSQL_PASSWORD'), getenv('CLOUDRON_MYSQL_DATABASE'), (int) getenv('CLOUDRON_MYSQL_PORT'));
$result = $db->query("SELECT COUNT(*) FROM user WHERE username = 'admin' AND usergroup = 3");
exit($result && (int) $result->fetch_row()[0] === 1 ? 0 : 1);
