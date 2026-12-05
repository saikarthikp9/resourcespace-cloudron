<?php
$db = new mysqli(getenv('CLOUDRON_MYSQL_HOST'), getenv('CLOUDRON_MYSQL_USERNAME'), getenv('CLOUDRON_MYSQL_PASSWORD'), getenv('CLOUDRON_MYSQL_DATABASE'), (int) getenv('CLOUDRON_MYSQL_PORT'));
$result = $db->query('SHOW TABLES');
exit($result && $result->num_rows === 0 ? 0 : 1);
