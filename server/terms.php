<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// Simple GET endpoint returning Terms & Conditions content
$data = [
    'status' => 'success',
    'content' => "<h2>Terms & Conditions</h2>\n<p>Welcome to Southeast Asia Agriculture app. By using our service you agree to the following terms and conditions. \nYou must not misuse the service. Content is provided for informational purposes only.</p>\n<p><strong>Use limitations:</strong> You shall not republish content without permission. The app and content are provided \"as is\" without warranties.</p>\n<p>If you have questions contact support@southeastasiaagriculture.com</p>"
];

echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);

?>