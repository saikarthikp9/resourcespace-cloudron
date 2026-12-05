
// Cloudron addon values may change after a restore or restart.
$mysql_server = getenv('CLOUDRON_MYSQL_HOST');
$mysql_server_port = (int) getenv('CLOUDRON_MYSQL_PORT');
$mysql_username = getenv('CLOUDRON_MYSQL_USERNAME');
$mysql_password = getenv('CLOUDRON_MYSQL_PASSWORD');
$mysql_db = getenv('CLOUDRON_MYSQL_DATABASE');
$baseurl = getenv('CLOUDRON_APP_ORIGIN');
$email_from = getenv('CLOUDRON_MAIL_FROM');
$use_smtp = true;
$use_phpmailer = true;
$smtp_host = getenv('CLOUDRON_MAIL_SMTP_SERVER');
$smtp_port = (int) getenv('CLOUDRON_MAIL_SMTP_PORT');
$smtp_auth = true;
$smtp_username = getenv('CLOUDRON_MAIL_SMTP_USERNAME');
$smtp_password = getenv('CLOUDRON_MAIL_SMTP_PASSWORD');
$smtp_secure = '';
$hide_real_filepath = true;
