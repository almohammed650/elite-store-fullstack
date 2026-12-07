<?php
require 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// 1. جلب جميع المنتجات (GET api.php?action=products)
if ($method === 'GET' && $action === 'products') {
    $stmt = $pdo->query("SELECT * FROM products ORDER BY id DESC");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC), JSON_UNESCAPED_UNICODE);
    exit();
}

// 2. جلب الطلبات المسجلة (GET api.php?action=orders)
if ($method === 'GET' && $action === 'orders') {
    $stmt = $pdo->query("SELECT * FROM orders ORDER BY id DESC");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC), JSON_UNESCAPED_UNICODE);
    exit();
}

// قراءة البيانات القادمة بصيغة JSON من Flutter
$input = json_decode(file_get_contents("php://input"), true);

// 3. إضافة منتج جديد (POST api.php?action=add_product)
if ($method === 'POST' && $action === 'add_product') {
    $stmt = $pdo->prepare("INSERT INTO products (name, category, price, image_url) VALUES (?, ?, ?, ?)");
    $stmt->execute([$input['name'], $input['category'], $input['price'], $input['image_url']]);
    echo json_encode(["message" => "تمت إضافة المنتج بنجاح"]);
    exit();
}

// 4. إنشاء طلب جديد وحساب السعر في الخادم (POST api.php?action=create_order)
if ($method === 'POST' && $action === 'create_order') {
    $customerName = trim($input['customer_name'] ?? '');
    $productIds = $input['product_ids'] ?? [];

    if (empty($customerName) || empty($productIds)) {
        http_response_code(400);
        echo json_encode(["error" => "بيانات الطلب غير مكتملة"], JSON_UNESCAPED_UNICODE);
        exit();
    }

    // جلب الأسعار الفعلية من MySQL لمنع التلاعب بالأسعار من تطبيق Flutter
    $placeholders = implode(',', array_fill(0, count($productIds), '?'));
    $stmt = $pdo->prepare("SELECT name, price FROM products WHERE id IN ($placeholders)");
    $stmt->execute($productIds);
    $selectedProducts = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $totalPrice = 0;
    $names = [];
    foreach ($selectedProducts as $p) {
        $totalPrice += (float)$p['price'];
        $names[] = $p['name'];
    }

    $summary = implode(' + ', $names);
    $insertStmt = $pdo->prepare("INSERT INTO orders (customer_name, items_summary, total_price) VALUES (?, ?, ?)");
    $insertStmt->execute([$customerName, $summary, $totalPrice]);

    echo json_encode([
        "message" => "تم حفظ الطلب بنجاح",
        "total_price" => $totalPrice
    ]);
    exit();
    
}
// 7. تعديل منتج موجود (POST api.php?action=update_product)
if ($method === 'POST' && $action === 'update_product') {
    $stmt = $pdo->prepare("UPDATE products SET name = ?, category = ?, price = ?, image_url = ? WHERE id = ?");
    $stmt->execute([$input['name'], $input['category'], $input['price'], $input['image_url'] ?? '', $input['id']]);
    echo json_encode(["message" => "تم تعديل المنتج"], JSON_UNESCAPED_UNICODE);
    exit();
}

// 8. حذف منتج (POST api.php?action=delete_product)
if ($method === 'POST' && $action === 'delete_product') {
    $stmt = $pdo->prepare("DELETE FROM products WHERE id = ?");
    $stmt->execute([$input['id']]);
    echo json_encode(["message" => "تم حذف المنتج"], JSON_UNESCAPED_UNICODE);
    exit();
}

?>
