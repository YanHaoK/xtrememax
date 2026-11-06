<?php
// Loaded from the host's tmpfs, never generated into Terraform state or user-data.
$app = json_decode(file_get_contents('/run/wp-secret.json'), true, 512, JSON_THROW_ON_ERROR);
define('DB_NAME', $app['dbname']);
define('DB_USER', $app['username']);
define('DB_PASSWORD', $app['password']);
define('DB_HOST', $app['host']);
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');
define('MYSQL_CLIENT_FLAGS', MYSQLI_CLIENT_SSL);
// mysqlnd uses the container trust store, extended with the RDS CA on startup.
foreach ($app['salts'] as $key => $value) {
    define($key, $value);
}
unset($app);
define('WP_HOME', getenv('WP_SITE_URL'));
define('WP_SITEURL', getenv('WP_SITE_URL'));
define('FORCE_SSL_ADMIN', true);
// Only ALB can reach this server, and only the HTTPS listener forwards requests.
if (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
    $_SERVER['HTTPS'] = 'on';
}
define('DISALLOW_FILE_EDIT', true);
define('DISALLOW_FILE_MODS', true);
define('AUTOMATIC_UPDATER_DISABLED', true);
define('WP_DEBUG', false);
$table_prefix = 'wp_';
if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}
require_once ABSPATH . 'wp-settings.php';
