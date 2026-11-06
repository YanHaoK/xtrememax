<?php
// Health does not require WordPress installation; it verifies DB TLS and shared storage.
header('Content-Type: text/plain');
try {
    $app = json_decode(file_get_contents('/run/wp-secret.json'), true, 512, JSON_THROW_ON_ERROR);
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    $db = mysqli_init();
    $db->options(MYSQLI_OPT_CONNECT_TIMEOUT, 3);
    $db->ssl_set(null, null, '/run/rds-ca.pem', null, null);
    $db->real_connect($app['host'], $app['username'], $app['password'], $app['dbname'], 3306, null, MYSQLI_CLIENT_SSL);
    $cipher = $db->query("SHOW SESSION STATUS LIKE 'Ssl_cipher'")->fetch_row();
    if (empty($cipher[1])) {
        throw new RuntimeException('TLS required');
    }
    $db->close();
    if (!is_writable(__DIR__ . '/wp-content/uploads')) {
        throw new RuntimeException('Shared storage unavailable');
    }
    http_response_code(200);
    echo "ok\n";
} catch (Throwable $error) {
    http_response_code(503);
    // Never expose SQL errors, credentials or internal topology to clients.
    echo "unavailable\n";
}
