<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// Simple GET endpoint returning Privacy Policy content
$data = [
    'status' => 'success',
    'content' => "<h2>Privacy Policy</h2>\n<p>We respect your privacy. This document describes how we collect and use personal information.</p>\n<ul>\n<li><strong>Data collected:</strong> account name, email, preferences, and analytics information.</li>\n<li><strong>Use of data:</strong> to provide services, personalize content, and improve the app.</li>\n<li><strong>Third parties:</strong> we do not sell your personal data.</li>\n</ul>\n<p>Contact privacy@southeastasiaagriculture.com for requests.</p>"
];

echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);

?>