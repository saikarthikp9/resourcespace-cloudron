<?php

// Existing installations also need a persistent default for staged downloads.
$path = '/app/data/config.php';
$marker = '// Cloudron S3 Offload staging default';
if (is_link($path) || !is_file($path)) {
    throw new RuntimeException('Expected a regular ResourceSpace configuration file.');
}
$config = file_get_contents($path);
if ($config === false) {
    throw new RuntimeException('Unable to read ResourceSpace configuration.');
}
if (str_contains($config, $marker)) {
    exit(0);
}
$open = strpos($config, '<?php');
if ($open === false) {
    throw new RuntimeException('ResourceSpace configuration has no PHP opening tag.');
}
$insert = "\n{$marker}\n\$s3_offload_stage_dir = '/app/data/s3-offload-stage';\n";
$offset = $open + strlen('<?php');
$updated = substr($config, 0, $offset) . $insert . substr($config, $offset);
token_get_all($updated, TOKEN_PARSE);
$stat = stat($path);
$temporary = tempnam(dirname($path), '.config-');
if ($stat === false || $temporary === false) {
    throw new RuntimeException('Unable to prepare ResourceSpace configuration update.');
}
try {
    if (file_put_contents($temporary, $updated) === false
        || !chmod($temporary, $stat['mode'] & 0777)
        || !chown($temporary, $stat['uid'])
        || !chgrp($temporary, $stat['gid'])
        || !rename($temporary, $path)) {
        throw new RuntimeException('Unable to update ResourceSpace configuration.');
    }
} finally {
    if (is_file($temporary)) {
        unlink($temporary);
    }
}
