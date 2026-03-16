# 🎂 App Bán Bánh Online – Flutter + SQLite

## Mô tả dự án

**Bakery Shop Mobile Application** là ứng dụng bán bánh ngọt trên nền tảng di động, được phát triển thuần bằng **Flutter (Dart)** với cơ sở dữ liệu cục bộ **SQLite**.

Ứng dụng cho phép người dùng đăng ký, đăng nhập, xem danh sách sản phẩm, thêm vào giỏ hàng, đặt hàng và thanh toán. Hệ thống gồm hai vai trò chính: **Customer** và **Manager**.

---

## 1. Vai trò hệ thống

### 1.1 Customer

Người dùng sử dụng ứng dụng để xem sản phẩm, đặt hàng và theo dõi trạng thái đơn hàng.

### 1.2 Manager (Admin)

Người quản lý hệ thống, có quyền quản lý sản phẩm, danh mục và xử lý đơn hàng.

---

## 2. Chức năng phía Customer

### 2.1 Authentication

- Đăng ký tài khoản
- Đăng nhập
- Đăng xuất

### 2.2 Sản phẩm

- Xem danh sách sản phẩm
- Tìm kiếm sản phẩm
- Xem chi tiết sản phẩm
- Lọc sản phẩm theo danh mục

**Danh mục mẫu:**

- Cake
- Cupcake
- Bread
- Dessert

### 2.3 Giỏ hàng

- Thêm sản phẩm vào giỏ
- Cập nhật số lượng
- Xóa sản phẩm khỏi giỏ
- Xem giỏ hàng

### 2.4 Đặt hàng

- Checkout đơn hàng
- Nhập thông tin giao hàng
- Xem tóm tắt đơn hàng
- Xác nhận đặt hàng

### 2.5 Thanh toán

Hỗ trợ hai phương thức:

- **MoMo** – Mô phỏng luồng thanh toán (không kết nối API thật)
- **COD** – Thanh toán khi nhận hàng

**Luồng thanh toán:**

```
Giỏ hàng → Checkout → Chọn phương thức → Xác nhận → Đặt hàng thành công
```

### 2.6 Lịch sử đơn hàng

- Xem danh sách đơn đã đặt
- Xem chi tiết từng đơn hàng
- Theo dõi trạng thái đơn hàng

**Trạng thái đơn hàng:**

| Trạng thái  | Mô tả         |
| ----------- | ------------- |
| `Pending`   | Chờ xác nhận  |
| `Confirmed` | Đã xác nhận   |
| `Preparing` | Đang chuẩn bị |
| `Shipping`  | Đang giao     |
| `Completed` | Hoàn thành    |
| `Cancelled` | Đã hủy        |

### 2.7 Hồ sơ người dùng

- Xem thông tin cá nhân
- Cập nhật hồ sơ
- Đổi mật khẩu

---

## 3. Chức năng Manager (Admin)

### 3.1 Quản lý sản phẩm

- Thêm sản phẩm mới
- Chỉnh sửa sản phẩm
- Xóa sản phẩm
- Xem danh sách sản phẩm
- Thêm ảnh sản phẩm (lưu local)

### 3.2 Quản lý danh mục

- Thêm danh mục
- Chỉnh sửa danh mục
- Xóa danh mục
- Xem danh sách danh mục

### 3.3 Quản lý đơn hàng

- Xem tất cả đơn hàng
- Xem chi tiết đơn hàng
- Cập nhật trạng thái đơn hàng
- Hủy đơn hàng

### 3.4 Dashboard _(tuỳ chọn)_

- Tổng số đơn hàng
- Tổng doanh thu
- Tổng số sản phẩm
- Đơn hàng gần đây

---

## 4. Database – SQLite

Dữ liệu được lưu cục bộ bằng SQLite thông qua package `sqflite`.

### 4.1 Bảng `users`

| Cột       | Kiểu    | Ghi chú                   |
| --------- | ------- | ------------------------- |
| id        | INTEGER | PRIMARY KEY AUTOINCREMENT |
| name      | TEXT    |                           |
| email     | TEXT    | UNIQUE                    |
| password  | TEXT    |                           |
| phone     | TEXT    |                           |
| address   | TEXT    |                           |
| role      | TEXT    | `customer` hoặc `manager` |
| createdAt | TEXT    |                           |

### 4.2 Bảng `products`

| Cột         | Kiểu    | Ghi chú                     |
| ----------- | ------- | --------------------------- |
| id          | INTEGER | PRIMARY KEY AUTOINCREMENT   |
| name        | TEXT    |                             |
| description | TEXT    |                             |
| price       | REAL    |                             |
| image       | TEXT    | Đường dẫn ảnh local         |
| categoryId  | INTEGER | FOREIGN KEY → categories    |
| stock       | INTEGER |                             |
| status      | TEXT    | `available` / `unavailable` |
| createdAt   | TEXT    |                             |

### 4.3 Bảng `categories`

| Cột         | Kiểu    | Ghi chú                   |
| ----------- | ------- | ------------------------- |
| id          | INTEGER | PRIMARY KEY AUTOINCREMENT |
| name        | TEXT    |                           |
| description | TEXT    |                           |

### 4.4 Bảng `cart_items`

> Vì dùng SQLite local, mỗi user chỉ có một giỏ hàng duy nhất nên không cần bảng `cart` riêng. `userId` được lưu thẳng vào `cart_items`.

| Cột       | Kiểu    | Ghi chú                   |
| --------- | ------- | ------------------------- |
| id        | INTEGER | PRIMARY KEY AUTOINCREMENT |
| userId    | INTEGER | FOREIGN KEY → users       |
| productId | INTEGER | FOREIGN KEY → products    |
| quantity  | INTEGER |                           |

### 4.5 Bảng `orders`

| Cột             | Kiểu    | Ghi chú                   |
| --------------- | ------- | ------------------------- |
| id              | INTEGER | PRIMARY KEY AUTOINCREMENT |
| userId          | INTEGER | FOREIGN KEY → users       |
| totalPrice      | REAL    |                           |
| status          | TEXT    | Xem trạng thái mục 2.6    |
| paymentMethod   | TEXT    | `momo` hoặc `cod`         |
| paymentStatus   | TEXT    | `paid` / `unpaid`         |
| shippingAddress | TEXT    |                           |
| createdAt       | TEXT    |                           |

### 4.6 Bảng `order_items`

| Cột       | Kiểu    | Ghi chú                   |
| --------- | ------- | ------------------------- |
| id        | INTEGER | PRIMARY KEY AUTOINCREMENT |
| orderId   | INTEGER | FOREIGN KEY → orders      |
| productId | INTEGER | FOREIGN KEY → products    |
| price     | REAL    | Giá tại thời điểm mua     |
| quantity  | INTEGER |                           |

---

## 5. Màn hình Flutter

### 5.1 Màn hình Customer

| Màn hình              | Mô tả                      |
| --------------------- | -------------------------- |
| Splash Screen         | Màn hình khởi động         |
| Login Screen          | Đăng nhập                  |
| Register Screen       | Đăng ký                    |
| Home Screen           | Danh sách sản phẩm         |
| Product Detail Screen | Chi tiết sản phẩm          |
| Cart Screen           | Giỏ hàng                   |
| Checkout Screen       | Xác nhận đơn hàng          |
| Payment Screen        | Chọn & xác nhận thanh toán |
| Order Success Screen  | Đặt hàng thành công        |
| Order History Screen  | Lịch sử đơn hàng           |
| Order Detail Screen   | Chi tiết đơn hàng          |
| Profile Screen        | Hồ sơ cá nhân              |

### 5.2 Màn hình Manager (Admin)

| Màn hình              | Mô tả                          |
| --------------------- | ------------------------------ |
| Admin Dashboard       | Tổng quan hệ thống             |
| Product List          | Danh sách sản phẩm             |
| Create / Edit Product | Thêm / sửa sản phẩm            |
| Category Management   | Quản lý danh mục               |
| Order Management      | Danh sách đơn hàng             |
| Order Detail (Admin)  | Chi tiết & cập nhật trạng thái |

---

## 6. Luồng mua hàng

```
Mở ứng dụng
   └─→ Xem danh sách bánh
         └─→ Chọn sản phẩm
               └─→ Thêm vào giỏ hàng
                     └─→ Xem giỏ hàng
                           └─→ Checkout
                                 └─→ Chọn phương thức thanh toán
                                       ├─→ MoMo → Xác nhận → Đặt hàng thành công
                                       └─→ COD   → Đặt hàng thành công
                                                         └─→ Manager xử lý đơn hàng
```

---

## 7. Công nghệ sử dụng

| Thành phần       | Công nghệ                                    |
| ---------------- | -------------------------------------------- |
| Ngôn ngữ         | Dart                                         |
| Framework        | Flutter                                      |
| Database         | SQLite (`sqflite`)                           |
| State Management | Provider (`provider`)                        |
| Local Storage    | `shared_preferences` (lưu session đăng nhập) |
| Ảnh sản phẩm     | `image_picker` + lưu local path              |

---

## 8. Dependencies (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Database
  sqflite: ^2.3.0
  path: ^1.9.0

  # State Management
  provider: ^6.1.2

  # Local Storage (lưu session login)
  shared_preferences: ^2.2.3

  # Image
  image_picker: ^1.1.2

  # UI hỗ trợ
  cached_network_image: ^3.3.1
  flutter_rating_bar: ^4.0.1
  intl: ^0.19.0
```

---

## 9. Thiết kế UI/UX

### 9.1 Phong cách thiết kế

| Thuộc tính | Định hướng                                    |
| ---------- | --------------------------------------------- |
| Style      | Flat Design – Clean & Minimal                 |
| Cảm xúc    | Ngọt ngào, hiện đại, nữ tính                  |
| Font chính | `Poppins` (tiêu đề) + `Nunito` (body)         |
| Bo góc     | `BorderRadius: 16px` cho card, `20px` cho nút |
| Icon style | Outlined icons (Material Symbols)             |
| Hình ảnh   | Ảnh bánh nền trắng / pastel, shadow nhẹ       |

---

### 9.2 Bảng màu – Rose Macaron 🌸

#### Màu chính

| Tên          | Hex       | Vai trò                             |
| ------------ | --------- | ----------------------------------- |
| Blush White  | `#FFF0F5` | Màu nền chính toàn app              |
| Deep Rose    | `#E05A8A` | Màu CTA – nút bấm, giá, highlight   |
| Petal Pink   | `#F9B8D0` | Card sản phẩm, chip danh mục active |
| Soft Blossom | `#F7E6EF` | Nền card thứ cấp, input background  |
| Berry Dark   | `#4A1A30` | Text tiêu đề chính                  |
| Muted Rose   | `#B07090` | Text phụ, placeholder, ghi chú      |

#### Màu trạng thái đơn hàng

| Trạng thái | Màu nền   | Màu chữ / viền | Hex       |
| ---------- | --------- | -------------- | --------- |
| Pending    | `#FFF8E1` | `#7A5500`      | `#FFCC57` |
| Confirmed  | `#EEF3FF` | `#1A3A8A`      | `#7B9EF5` |
| Preparing  | `#FFF0F5` | `#7D2D4F`      | `#E05A8A` |
| Shipping   | `#E8F4FD` | `#0B4A7A`      | `#4BAEE8` |
| Completed  | `#EDFAF3` | `#1A5C3A`      | `#3BB87A` |
| Cancelled  | `#F5F5F5` | `#555555`      | `#BBBBBB` |

---

### 9.3 Typography

| Loại            | Font    | Size | Weight | Màu                   |
| --------------- | ------- | ---- | ------ | --------------------- |
| App Name / Logo | Poppins | 24sp | 700    | `#4A1A30`             |
| Screen Title    | Poppins | 20sp | 600    | `#4A1A30`             |
| Section Heading | Poppins | 16sp | 600    | `#4A1A30`             |
| Body Text       | Nunito  | 14sp | 400    | `#4A1A30` opacity 80% |
| Price           | Nunito  | 16sp | 700    | `#E05A8A`             |
| Caption / Muted | Nunito  | 12sp | 400    | `#B07090`             |
| Button Label    | Poppins | 14sp | 600    | `#FFFFFF`             |

---

### 9.4 Components

#### Nút bấm (Button)

```
Primary Button:
  Background : #E05A8A
  Text       : #FFFFFF  |  font Poppins 14sp 600
  BorderRadius: 20dp
  Padding    : 14dp vertical · 28dp horizontal
  Shadow     : elevation 2dp

Ghost Button:
  Background : transparent
  Border     : 1.5dp solid #E05A8A
  Text       : #E05A8A
```

#### Card sản phẩm (Product Card)

```
Background   : #FFFFFF
BorderRadius : 16dp
Shadow       : elevation 3dp  |  color #F9B8D0 20%
Image ratio  : 1:1  |  bo góc top 16dp
Price color  : #E05A8A  |  Poppins 700
Name color   : #4A1A30  |  Poppins 500
Badge "Mới"  : background #E05A8A · text #FFFFFF · radius 20dp
```

#### Input Field

```
Background   : #F7E6EF
BorderRadius : 12dp
Border focus : 1.5dp solid #E05A8A
Placeholder  : #B07090
Text         : #4A1A30
```

#### Bottom Navigation Bar

```
Background        : #FFFFFF
Shadow            : top shadow 4dp
Icon active       : #E05A8A  (filled)
Icon inactive     : #B07090  (outlined)
Label active      : #E05A8A  |  Nunito 500
```

#### Category Chip

```
Active   → background #F9B8D0  · text #7D2D4F  · border #E05A8A
Inactive → background #F7E6EF  · text #B07090  · border transparent
BorderRadius: 20dp
```

---

### 9.5 Thiết kế từng màn hình

#### Splash Screen

- Nền gradient nhẹ từ `#FFF0F5` → `#F7E6EF`
- Logo + tên app canh giữa
- Animation: logo scale in + fade

#### Home Screen

- AppBar: tên app + icon giỏ hàng (badge đỏ khi có sản phẩm)
- Banner khuyến mãi: card bo góc 16dp, nền `#F9B8D0`
- Category chips scroll ngang
- Sản phẩm hiển thị dạng grid 2 cột

#### Product Detail Screen

- Ảnh sản phẩm chiếm 45% chiều cao màn hình
- Tên, giá, mô tả bên dưới
- Nút tăng/giảm số lượng + nút "Thêm vào giỏ" dính dưới màn hình (sticky bottom)

#### Cart Screen

- Danh sách item dạng list, swipe để xóa
- Tổng tiền sticky bottom
- Nút "Đặt hàng" màu `#E05A8A` full width

#### Order Success Screen

- Icon checkmark tròn màu `#3BB87A`
- Text xác nhận + mã đơn hàng
- Nút "Xem đơn hàng" + "Về trang chủ"

---

### 9.6 Flutter ThemeData

```dart
ThemeData(
  colorScheme: ColorScheme.light(
    primary:    Color(0xFFE05A8A),
    secondary:  Color(0xFFF9B8D0),
    surface:    Color(0xFFFFF0F5),
    background: Color(0xFFFFF0F5),
    onPrimary:  Colors.white,
    onSurface:  Color(0xFF4A1A30),
  ),
  scaffoldBackgroundColor: Color(0xFFFFF0F5),
  fontFamily: 'Nunito',
  appBarTheme: AppBarTheme(
    backgroundColor: Color(0xFFFFF0F5),
    foregroundColor: Color(0xFF4A1A30),
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFE05A8A),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
    ),
  ),
  cardTheme: CardTheme(
    color: Colors.white,
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Color(0xFFF7E6EF),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Color(0xFFE05A8A), width: 1.5),
    ),
    hintStyle: TextStyle(color: Color(0xFFB07090)),
  ),
)
```

---

## 10. Cấu trúc thư mục gợi ý

```
lib/
├── main.dart
├── models/
│   ├── user.dart
│   ├── product.dart
│   ├── category.dart
│   ├── cart.dart
│   ├── cart_item.dart
│   ├── order.dart
│   └── order_item.dart
├── database/
│   └── db_helper.dart
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── customer/
│   │   ├── home_screen.dart
│   │   ├── product_detail_screen.dart
│   │   ├── cart_screen.dart
│   │   ├── checkout_screen.dart
│   │   ├── order_success_screen.dart
│   │   ├── order_history_screen.dart
│   │   ├── order_detail_screen.dart
│   │   └── profile_screen.dart
│   └── admin/
│       ├── dashboard_screen.dart
│       ├── product_list_screen.dart
│       ├── product_form_screen.dart
│       ├── category_screen.dart
│       ├── order_list_screen.dart
│       └── order_detail_screen.dart
├── widgets/
│   ├── product_card.dart
│   ├── order_status_badge.dart
│   ├── category_chip.dart
│   ├── cart_item_tile.dart
│   └── loading_indicator.dart
├── providers/
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   ├── cart_provider.dart
│   └── order_provider.dart
└── utils/
    ├── constants.dart
    └── helpers.dart
```

---

## 11. Kỹ thuật – Validate & Xử lý lỗi (Anti-Crash cho Demo)

> Mục tiêu: **không để bất kỳ màn hình nào crash trong lúc demo.** Mỗi luồng dữ liệu đều phải có kiểm tra đầu vào, xử lý ngoại lệ và thông báo lỗi thân thiện cho người dùng.

---

### 11.1 Validate Form – Authentication

#### Đăng ký (`Register`)

```dart
// validators/auth_validator.dart

static String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập họ tên';
  if (value.trim().length < 2) return 'Họ tên phải có ít nhất 2 ký tự';
  return null;
}

static String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập email';
  final emailRegex = RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$');
  if (!emailRegex.hasMatch(value.trim())) return 'Email không hợp lệ';
  return null;
}

static String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
  if (value.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
  return null;
}

static String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) return 'Vui lòng xác nhận mật khẩu';
  if (value != password) return 'Mật khẩu xác nhận không khớp';
  return null;
}

static String? validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập số điện thoại';
  final phoneRegex = RegExp(r'^(0[3|5|7|8|9])+([0-9]{8})$');
  if (!phoneRegex.hasMatch(value.trim())) return 'Số điện thoại không hợp lệ';
  return null;
}
```

**Kiểm tra email trùng khi đăng ký:**

```dart
// Trong AuthProvider
Future<String?> register(UserModel user) async {
  final existing = await _db.getUserByEmail(user.email);
  if (existing != null) return 'Email này đã được sử dụng';
  // tiến hành insert...
  return null; // null = thành công
}
```

---

#### Đăng nhập (`Login`)

```dart
// Không để crash khi DB trả về null
Future<String?> login(String email, String password) async {
  if (email.trim().isEmpty || password.isEmpty) {
    return 'Vui lòng nhập đầy đủ thông tin';
  }
  final user = await _db.getUserByEmail(email.trim());
  if (user == null) return 'Email không tồn tại';
  if (user.password != password) return 'Mật khẩu không đúng';
  return null;
}
```

---

### 11.2 Validate Form – Sản phẩm (Manager)

```dart
static String? validateProductName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập tên sản phẩm';
  if (value.trim().length > 100) return 'Tên sản phẩm tối đa 100 ký tự';
  return null;
}

static String? validatePrice(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập giá';
  final price = double.tryParse(value.trim());
  if (price == null) return 'Giá phải là số hợp lệ';
  if (price <= 0) return 'Giá phải lớn hơn 0';
  if (price > 100000000) return 'Giá không hợp lệ';
  return null;
}

static String? validateStock(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập số lượng';
  final stock = int.tryParse(value.trim());
  if (stock == null) return 'Số lượng phải là số nguyên';
  if (stock < 0) return 'Số lượng không được âm';
  return null;
}

static String? validateCategory(int? categoryId) {
  if (categoryId == null) return 'Vui lòng chọn danh mục';
  return null;
}
```

---

### 11.3 Validate Form – Checkout

```dart
static String? validateAddress(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập địa chỉ giao hàng';
  if (value.trim().length < 10) return 'Địa chỉ quá ngắn, vui lòng nhập đầy đủ';
  return null;
}

// Kiểm tra giỏ hàng không rỗng trước khi cho vào màn checkout
void proceedToCheckout(BuildContext context) {
  if (cartItems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Giỏ hàng đang trống!')),
    );
    return;
  }
  Navigator.pushNamed(context, '/checkout');
}

// Kiểm tra tồn kho trước khi đặt hàng
Future<String?> validateStockBeforeOrder(List<CartItem> items) async {
  for (final item in items) {
    final product = await _db.getProductById(item.productId);
    if (product == null) return 'Sản phẩm "${item.productId}" không còn tồn tại';
    if (product.stock < item.quantity) {
      return 'Sản phẩm "${product.name}" chỉ còn ${product.stock} cái';
    }
  }
  return null;
}
```

---

### 11.4 Xử lý lỗi SQLite – DBHelper

> **Nguyên tắc:** Mọi thao tác DB đều bọc trong `try-catch`. Không để lỗi DB crash app.

```dart
// database/db_helper.dart

Future<int?> insertUser(UserModel user) async {
  try {
    final db = await database;
    return await db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  } catch (e) {
    debugPrint('DBHelper insertUser error: $e');
    return null; // trả về null để tầng trên xử lý
  }
}

Future<List<ProductModel>> getProducts() async {
  try {
    final db = await database;
    final maps = await db.query('products');
    return maps.map((e) => ProductModel.fromMap(e)).toList();
  } catch (e) {
    debugPrint('DBHelper getProducts error: $e');
    return []; // trả về list rỗng, không crash
  }
}

Future<bool> updateOrderStatus(int orderId, String status) async {
  try {
    final db = await database;
    final count = await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
    return count > 0;
  } catch (e) {
    debugPrint('DBHelper updateOrderStatus error: $e');
    return false;
  }
}
```

---

### 11.5 Xử lý lỗi UI – Loading / Empty / Error States

> Mỗi màn hình có dữ liệu async **bắt buộc** phải xử lý đủ 3 trạng thái: loading, empty, error.

```dart
// Ví dụ áp dụng cho Home Screen
Consumer<ProductProvider>(
  builder: (context, provider, _) {
    // 1. Đang tải
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. Có lỗi
    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(provider.errorMessage!),
            TextButton(
              onPressed: () => provider.loadProducts(),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }
    // 3. Danh sách rỗng
    if (provider.products.isEmpty) {
      return const Center(child: Text('Chưa có sản phẩm nào'));
    }
    // 4. Hiển thị bình thường
    return GridView.builder(/* ... */);
  },
)
```

---

### 11.6 Xử lý lỗi Navigation – Route Guard

> Chặn người dùng chưa đăng nhập truy cập vào các màn hình cần auth.

```dart
// utils/route_guard.dart
Route<dynamic> generateRoute(RouteSettings settings) {
  final isLoggedIn = AuthProvider.instance.currentUser != null;

  // Danh sách màn hình cần đăng nhập
  const protectedRoutes = ['/home', '/cart', '/checkout', '/profile', '/orders'];

  if (protectedRoutes.contains(settings.name) && !isLoggedIn) {
    return MaterialPageRoute(builder: (_) => const LoginScreen());
  }

  switch (settings.name) {
    case '/home':   return MaterialPageRoute(builder: (_) => const HomeScreen());
    case '/cart':   return MaterialPageRoute(builder: (_) => const CartScreen());
    case '/checkout': return MaterialPageRoute(builder: (_) => const CheckoutScreen());
    // ... các route khác
    default:
      return MaterialPageRoute(builder: (_) => const SplashScreen());
  }
}
```

---

### 11.7 Xử lý lỗi Image – Ảnh không tồn tại

> Ảnh sản phẩm lưu local path — nếu file bị xóa hoặc path sai, app không được crash.

```dart
// Dùng errorBuilder thay vì để crash
Widget buildProductImage(String? imagePath) {
  if (imagePath == null || imagePath.isEmpty) {
    return _placeholderImage();
  }
  return Image.file(
    File(imagePath),
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => _placeholderImage(),
  );
}

Widget _placeholderImage() {
  return Container(
    color: const Color(0xFFF7E6EF),
    child: const Icon(Icons.bakery_dining, size: 48, color: Color(0xFFE05A8A)),
  );
}
```

---

### 11.8 Danh sách kiểm tra trước khi Demo

> ✅ = bắt buộc phải pass trước khi demo, không được bỏ qua.

#### Authentication

- [ ] ✅ Đăng ký với email trùng → hiện thông báo lỗi rõ ràng
- [ ] ✅ Đăng nhập sai mật khẩu → hiện thông báo, không crash
- [ ] ✅ Bỏ trống form → các field hiện lỗi inline ngay dưới input
- [ ] ✅ Nhập email sai định dạng → báo lỗi trước khi submit

#### Sản phẩm & Giỏ hàng

- [ ] ✅ Thêm sản phẩm hết hàng (stock = 0) → hiện thông báo, disable nút
- [ ] ✅ Tăng số lượng vượt tồn kho → giới hạn tối đa bằng stock
- [ ] ✅ Giỏ hàng rỗng → không cho vào màn checkout
- [ ] ✅ Ảnh sản phẩm lỗi / không tồn tại → hiện ảnh placeholder

#### Checkout & Đặt hàng

- [ ] ✅ Địa chỉ giao hàng bỏ trống → báo lỗi, không cho đặt
- [ ] ✅ Chưa chọn phương thức thanh toán → báo lỗi
- [ ] ✅ Tồn kho thay đổi giữa chừng → kiểm tra lại trước khi tạo order
- [ ] ✅ Đặt hàng thành công → trừ stock ngay lập tức trong DB

#### Manager

- [ ] ✅ Tạo sản phẩm thiếu tên / giá → hiện lỗi từng field
- [ ] ✅ Xóa danh mục đang có sản phẩm → cảnh báo hoặc chặn
- [ ] ✅ Xóa sản phẩm → xóa luôn cart_items liên quan (tránh orphan data)

#### Tổng quát

- [ ] ✅ Mọi màn hình async đều có loading indicator
- [ ] ✅ Không có màn hình nào hiển thị `null`, `[]`, hoặc text rỗng trần trụi
- [ ] ✅ Back button hoạt động đúng trên mọi màn hình
- [ ] ✅ Bàn phím ảo không che mất nút submit (dùng `resizeToAvoidBottomInset`)
- [ ] ✅ Chạy thử trên cả Android và iOS (hoặc emulator tương ứng) trước demo

Email: admin@bakery.com
Mật khẩu: password123
