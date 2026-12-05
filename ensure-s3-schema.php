<?php

// Only migrate an activated plugin; installations that do not use it remain untouched.
chdir('/app/code');
require '/app/code/include/boot.php';
if (is_plugin_activated('s3_offload')) {
    CheckDBStruct('/app/code/plugins/s3_offload/dbstruct');
}
