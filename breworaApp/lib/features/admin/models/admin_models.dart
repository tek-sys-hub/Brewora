import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';

enum OrderStatus { pending, preparing, readyToServe, served, delivered }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.readyToServe:
        return 'Ready to Serve';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }

  Color get badgeColor {
    switch (this) {
      case OrderStatus.pending:
        return AppColors.warningBadgeBg;
      case OrderStatus.preparing:
        return AppColors.infoBadgeBg;
      case OrderStatus.readyToServe:
        return AppColors.accent;
      case OrderStatus.served:
        return AppColors.successBadgeBg;
      case OrderStatus.delivered:
        return AppColors.deliveredBg;
    }
  }

  Color get badgeTextColor {
    switch (this) {
      case OrderStatus.pending:
      case OrderStatus.readyToServe:
        return AppColors.onAccent;
      case OrderStatus.preparing:
      case OrderStatus.served:
      case OrderStatus.delivered:
        return Colors.white;
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.readyToServe:
        return 2;
      case OrderStatus.served:
      case OrderStatus.delivered:
        return 3;
    }
  }

  String? get nextActionLabel {
    switch (this) {
      case OrderStatus.pending:
        return 'Mark as Preparing';
      case OrderStatus.preparing:
        return 'Mark Ready to Serve';
      case OrderStatus.readyToServe:
        return 'Mark as Served';
      case OrderStatus.served:
      case OrderStatus.delivered:
        return null;
    }
  }

  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.pending:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.readyToServe;
      case OrderStatus.readyToServe:
        return OrderStatus.served;
      case OrderStatus.served:
      case OrderStatus.delivered:
        return null;
    }
  }
}

class OrderItemModel {
  const OrderItemModel({
    required this.name,
    required this.price,
    required this.quantity,
    required this.icon,
    required this.accentColor,
    this.imagePath,
  });

  final String name;
  final int price;
  final int quantity;
  final FaIconData icon;
  final Color accentColor;
  final String? imagePath;
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.tableName,
    required this.status,
    required this.timeAgo,
    required this.items,
  });

  final String id;
  final String tableName;
  final OrderStatus status;
  final String timeAgo;
  final List<OrderItemModel> items;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  int get totalAmount =>
      items.fold(0, (sum, i) => sum + (i.price * i.quantity));

  OrderModel copyWith({OrderStatus? status}) {
    return OrderModel(
      id: id,
      tableName: tableName,
      status: status ?? this.status,
      timeAgo: timeAgo,
      items: items,
    );
  }
}

enum TableStatus { available, occupied, pending }

extension TableStatusX on TableStatus {
  String get label {
    switch (this) {
      case TableStatus.available:
        return 'Available';
      case TableStatus.occupied:
        return 'Occupied';
      case TableStatus.pending:
        return 'Pending';
    }
  }

  Color get color {
    switch (this) {
      case TableStatus.available:
        return AppColors.success;
      case TableStatus.occupied:
        return AppColors.danger;
      case TableStatus.pending:
        return AppColors.warning;
    }
  }
}

class TableModel {
  const TableModel({
    required this.code,
    required this.status,
    this.seats = 4,
    this.isWide = false,
  });

  final String code;
  final TableStatus status;
  final int seats;
  final bool isWide;

  TableModel copyWith({TableStatus? status}) {
    return TableModel(
      code: code,
      status: status ?? this.status,
      seats: seats,
      isWide: isWide,
    );
  }
}

enum MenuCategory { all, food, drinks, dessert }

extension MenuCategoryX on MenuCategory {
  String get label {
    switch (this) {
      case MenuCategory.all:
        return 'All';
      case MenuCategory.food:
        return 'Food';
      case MenuCategory.drinks:
        return 'Drinks';
      case MenuCategory.dessert:
        return 'Dessert';
    }
  }
}

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.isAvailable,
    this.imagePath,
    this.description = '',
    this.prepTimeMins = 12,
    this.tags = const [],
  });

  final String id;
  final String name;
  final int price;
  final MenuCategory category;
  final FaIconData icon;
  final Color accentColor;
  final bool isAvailable;
  final String? imagePath;
  final String description;
  final int prepTimeMins;
  final List<String> tags;

  MenuItemModel copyWith({
    String? name,
    int? price,
    MenuCategory? category,
    FaIconData? icon,
    bool? isAvailable,
    String? imagePath,
    String? description,
    int? prepTimeMins,
    List<String>? tags,
  }) {
    return MenuItemModel(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      accentColor: accentColor,
      isAvailable: isAvailable ?? this.isAvailable,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      prepTimeMins: prepTimeMins ?? this.prepTimeMins,
      tags: tags ?? this.tags,
    );
  }
}

class StaffMemberModel {
  const StaffMemberModel({
    required this.id,
    required this.role,
    required this.email,
    required this.isActive,
    required this.icon,
    required this.avatarColor,
    this.imagePath,
    this.name = '',
    this.phone = '',
    this.shift = 'Morning',
  });

  final String id;
  final String role;
  final String email;
  final bool isActive;
  final FaIconData icon;
  final Color avatarColor;
  final String? imagePath;
  final String name;
  final String phone;
  final String shift;

  StaffMemberModel copyWith({
    String? role,
    String? email,
    bool? isActive,
    FaIconData? icon,
    String? imagePath,
    String? name,
    String? phone,
    String? shift,
  }) {
    return StaffMemberModel(
      id: id,
      role: role ?? this.role,
      email: email ?? this.email,
      isActive: isActive ?? this.isActive,
      icon: icon ?? this.icon,
      avatarColor: avatarColor,
      imagePath: imagePath ?? this.imagePath,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      shift: shift ?? this.shift,
    );
  }
}

class TopDishModel {
  const TopDishModel({
    required this.name,
    required this.ordersCount,
    required this.icon,
    required this.accentColor,
    this.imagePath,
  });

  final String name;
  final int ordersCount;
  final FaIconData icon;
  final Color accentColor;
  final String? imagePath;
}

class AdminMockData {
  AdminMockData._();

  static List<OrderModel> initialOrders() => [
        const OrderModel(
          id: 'ORD-103',
          tableName: 'Table T3',
          status: OrderStatus.pending,
          timeAgo: '2m ago',
          items: [
            OrderItemModel(
              name: 'Margherita Pizza',
              price: 450,
              quantity: 1,
              icon: FontAwesomeIcons.pizzaSlice,
              accentColor: Color(0xFFE6994B),
              imagePath: 'assets/images/margherita_pizza.jpg',
            ),
            OrderItemModel(
              name: 'Latte',
              price: 270,
              quantity: 1,
              icon: FontAwesomeIcons.mugHot,
              accentColor: Color(0xFFD4A373),
              imagePath: 'assets/images/latte.jpg',
            ),
          ],
        ),
        const OrderModel(
          id: 'ORD-101',
          tableName: 'Table T1',
          status: OrderStatus.preparing,
          timeAgo: '4m ago',
          items: [
            OrderItemModel(
              name: 'Creamy Alfredo Pasta',
              price: 420,
              quantity: 1,
              icon: FontAwesomeIcons.bowlFood,
              accentColor: Color(0xFFE5C17B),
              imagePath: 'assets/images/alfredo_pasta.jpg',
            ),
          ],
        ),
        const OrderModel(
          id: 'ORD-105',
          tableName: 'Table T5',
          status: OrderStatus.served,
          timeAgo: '6m ago',
          items: [
            OrderItemModel(
              name: 'Margherita Pizza',
              price: 450,
              quantity: 2,
              icon: FontAwesomeIcons.pizzaSlice,
              accentColor: Color(0xFFE6994B),
              imagePath: 'assets/images/margherita_pizza.jpg',
            ),
            OrderItemModel(
              name: 'Club Sandwich',
              price: 340,
              quantity: 1,
              icon: FontAwesomeIcons.burger,
              accentColor: Color(0xFFD99A5B),
              imagePath: 'assets/images/club_sandwich.jpg',
            ),
          ],
        ),
        const OrderModel(
          id: 'ORD-107',
          tableName: 'Table T7',
          status: OrderStatus.preparing,
          timeAgo: '7m ago',
          items: [
            OrderItemModel(
              name: 'Creamy Alfredo Pasta',
              price: 420,
              quantity: 1,
              icon: FontAwesomeIcons.bowlFood,
              accentColor: Color(0xFFE5C17B),
              imagePath: 'assets/images/alfredo_pasta.jpg',
            ),
            OrderItemModel(
              name: 'Mocha',
              price: 260,
              quantity: 1,
              icon: FontAwesomeIcons.mugSaucer,
              accentColor: Color(0xFFC68B59),
              imagePath: 'assets/images/mocha.jpg',
            ),
          ],
        ),
        const OrderModel(
          id: 'ORD-102',
          tableName: 'Table T2',
          status: OrderStatus.delivered,
          timeAgo: '10m ago',
          items: [
            OrderItemModel(
              name: 'Latte',
              price: 240,
              quantity: 1,
              icon: FontAwesomeIcons.mugHot,
              accentColor: Color(0xFFD4A373),
              imagePath: 'assets/images/latte.jpg',
            ),
          ],
        ),
      ];

  static List<TableModel> initialTables() => const [
        TableModel(code: 'T1', status: TableStatus.available, seats: 4),
        TableModel(code: 'T2', status: TableStatus.occupied, seats: 4),
        TableModel(code: 'T3', status: TableStatus.pending, seats: 4),
        TableModel(code: 'T4', status: TableStatus.available, seats: 4),
        TableModel(code: 'T5', status: TableStatus.available, seats: 4),
        TableModel(code: 'T6', status: TableStatus.occupied, seats: 6),
        TableModel(code: 'T7', status: TableStatus.available, seats: 2),
        TableModel(code: 'T8', status: TableStatus.available, seats: 4),
        TableModel(code: 'T9', status: TableStatus.available, seats: 4),
        TableModel(
          code: 'T10',
          status: TableStatus.available,
          seats: 8,
          isWide: true,
        ),
        TableModel(
          code: 'T11',
          status: TableStatus.available,
          seats: 8,
          isWide: true,
        ),
      ];

  static List<MenuItemModel> initialMenuItems() => const [
        MenuItemModel(
          id: 'M1',
          name: 'Margherita Pizza',
          price: 450,
          category: MenuCategory.food,
          icon: FontAwesomeIcons.pizzaSlice,
          accentColor: Color(0xFFE6994B),
          isAvailable: true,
          imagePath: 'assets/images/margherita_pizza.jpg',
          description:
              'Wood-fired thin crust topped with San Marzano tomato sauce, fresh mozzarella, and sweet basil.',
          prepTimeMins: 15,
          tags: ['Veg', 'Bestseller'],
        ),
        MenuItemModel(
          id: 'M2',
          name: 'Creamy Alfredo Pasta',
          price: 420,
          category: MenuCategory.food,
          icon: FontAwesomeIcons.bowlFood,
          accentColor: Color(0xFFE5C17B),
          isAvailable: true,
          imagePath: 'assets/images/alfredo_pasta.jpg',
          description:
              'Silky fettuccine tossed in aged parmesan cream sauce with roasted garlic and herbs.',
          prepTimeMins: 14,
          tags: ['Veg', "Chef's Pick"],
        ),
        MenuItemModel(
          id: 'M3',
          name: 'Latte',
          price: 240,
          category: MenuCategory.drinks,
          icon: FontAwesomeIcons.mugHot,
          accentColor: Color(0xFFD4A373),
          isAvailable: true,
          imagePath: 'assets/images/latte.jpg',
          description:
              'Double-shot house roast espresso poured with velvety micro-foamed steamed milk.',
          prepTimeMins: 5,
          tags: ['Bestseller'],
        ),
        MenuItemModel(
          id: 'M4',
          name: 'Mocha',
          price: 260,
          category: MenuCategory.drinks,
          icon: FontAwesomeIcons.mugSaucer,
          accentColor: Color(0xFFC68B59),
          isAvailable: true,
          imagePath: 'assets/images/mocha.jpg',
          description:
              'Rich espresso blended with dark Belgian cocoa and steamed milk, finished with cocoa dust.',
          prepTimeMins: 6,
          tags: ["Chef's Pick"],
        ),
        MenuItemModel(
          id: 'M5',
          name: 'Club Sandwich',
          price: 380,
          category: MenuCategory.food,
          icon: FontAwesomeIcons.burger,
          accentColor: Color(0xFFD99A5B),
          isAvailable: true,
          imagePath: 'assets/images/club_sandwich.jpg',
          description:
              'Triple-decker toasted sourdough layered with grilled fillings, crisp greens, and house aioli.',
          prepTimeMins: 10,
          tags: ['Bestseller'],
        ),
        MenuItemModel(
          id: 'M6',
          name: 'Tiramisu Cake',
          price: 320,
          category: MenuCategory.dessert,
          icon: FontAwesomeIcons.cakeCandles,
          accentColor: Color(0xFFE6B98A),
          isAvailable: true,
          imagePath: 'assets/images/tiramisu.jpg',
          description:
              'Espresso-soaked ladyfingers layered with whipped mascarpone cream and bitter cocoa.',
          prepTimeMins: 5,
          tags: ['Veg', "Chef's Pick"],
        ),
      ];

  static const List<String> sampleProductImages = [
    'assets/images/margherita_pizza.jpg',
    'assets/images/alfredo_pasta.jpg',
    'assets/images/latte.jpg',
    'assets/images/mocha.jpg',
    'assets/images/club_sandwich.jpg',
    'assets/images/tiramisu.jpg',
  ];

  static List<StaffMemberModel> initialStaff() => const [
        StaffMemberModel(
          id: 'S1',
          name: 'Aarav Shrestha',
          role: 'Chef',
          email: 'chef@brewora.com',
          phone: '+977 9841002211',
          shift: 'Morning',
          isActive: true,
          icon: FontAwesomeIcons.utensils,
          avatarColor: Color(0xFFE6B98A),
          imagePath: 'assets/images/staff_chef.jpg',
        ),
        StaffMemberModel(
          id: 'S2',
          name: 'Rohan Gurung',
          role: 'Waiter',
          email: 'waiter@brewora.com',
          phone: '+977 9841002212',
          shift: 'Evening',
          isActive: true,
          icon: FontAwesomeIcons.bellConcierge,
          avatarColor: Color(0xFFD49A6A),
          imagePath: 'assets/images/staff_waiter.jpg',
        ),
        StaffMemberModel(
          id: 'S3',
          name: 'Sita Adhikari',
          role: 'Reception',
          email: 'reception@brewora.com',
          phone: '+977 9841002213',
          shift: 'Full Day',
          isActive: true,
          icon: FontAwesomeIcons.headset,
          avatarColor: Color(0xFFC8A27A),
          imagePath: 'assets/images/staff_reception.jpg',
        ),
        StaffMemberModel(
          id: 'S4',
          name: 'Bikash Tamang',
          role: 'Kitchen Staff',
          email: 'kitchen@brewora.com',
          phone: '+977 9841002214',
          shift: 'Morning',
          isActive: true,
          icon: FontAwesomeIcons.fireBurner,
          avatarColor: Color(0xFFB98B63),
          imagePath: 'assets/images/staff_kitchen.jpg',
        ),
      ];

  static const List<String> sampleStaffImages = [
    'assets/images/staff_chef.jpg',
    'assets/images/staff_waiter.jpg',
    'assets/images/staff_reception.jpg',
    'assets/images/staff_kitchen.jpg',
  ];

  static const List<TopDishModel> topDishes = [
    TopDishModel(
      name: 'Margherita Pizza',
      ordersCount: 32,
      icon: FontAwesomeIcons.pizzaSlice,
      accentColor: Color(0xFFE6994B),
      imagePath: 'assets/images/margherita_pizza.jpg',
    ),
    TopDishModel(
      name: 'Latte',
      ordersCount: 28,
      icon: FontAwesomeIcons.mugHot,
      accentColor: Color(0xFFD4A373),
      imagePath: 'assets/images/latte.jpg',
    ),
    TopDishModel(
      name: 'Creamy Alfredo Pasta',
      ordersCount: 21,
      icon: FontAwesomeIcons.bowlFood,
      accentColor: Color(0xFFE5C17B),
      imagePath: 'assets/images/alfredo_pasta.jpg',
    ),
  ];

  static String formatNpr(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return 'NPR $s';
    final lastThree = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final formattedRest = rest.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return 'NPR $formattedRest,$lastThree';
  }
}
