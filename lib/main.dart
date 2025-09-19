import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Home eBook',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const GroupsScreen(),
    );
  }
}

/// ==========================
/// شاشة المجموعات
/// ==========================
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final userId = "demoUser";

  /// المجموعات الأساسية
  final List<Map<String, String>> defaultGroups = const [
    {"id": "cook", "name": "طبخ", "asset": "assets/images/groups/cook.png"},
    {
      "id": "cleaning",
      "name": "تنظيف",
      "asset": "assets/images/groups/clean.png"
    },
    {"id": "tools", "name": "أدوات", "asset": "assets/images/groups/tools.png"},
    {
      "id": "health",
      "name": "الصحة والعناية",
      "asset": "assets/images/groups/health.png"
    },
  ];

  Future<void> addGroup() async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("groups")
        .add({
      "name": "مجموعة جديدة",
      "icon": "📦",
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              color: Colors.blue.shade50,
              child: const Center(
                child: Text(
                  "eBook",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text("المجموعات"),
          ],
        ),
      ),
      body: ListView(
        children: [
          // المجموعات الثابتة
          GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: defaultGroups.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (_, i) {
              final g = defaultGroups[i];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ItemsScreen(groupId: g["id"]!),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            g["asset"]!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        g["name"]!,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          ),

          // المجموعات الإضافية
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("users")
                .doc(userId)
                .collection("groups")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text("لا توجد مجموعات إضافية"));
              }

              final docs = snapshot.data!.docs;

              return Column(
                children: docs.map((doc) {
                  final group = doc.data() as Map<String, dynamic>;
                  final groupId = doc.id;
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: ListTile(
                      leading: Text(group["icon"] ?? "📦",
                          style: const TextStyle(fontSize: 22)),
                      title: Text(group["name"] ?? ""),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemsScreen(groupId: groupId),
                          ),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            tooltip: "تعديل المجموعة",
                            onPressed: () {
                              final controller =
                                  TextEditingController(text: group["name"]);
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("تعديل المجموعة"),
                                  content: TextField(
                                    controller: controller,
                                    decoration: const InputDecoration(
                                        labelText: "اسم المجموعة"),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("إلغاء"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        FirebaseFirestore.instance
                                            .collection("users")
                                            .doc(userId)
                                            .collection("groups")
                                            .doc(groupId)
                                            .update({"name": controller.text});
                                        Navigator.pop(context);
                                      },
                                      child: const Text("حفظ"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: "حذف المجموعة",
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("تأكيد الحذف"),
                                  content: const Text(
                                      "هل أنت متأكد أنك تريد حذف هذه المجموعة؟"),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("لا",
                                          style: TextStyle(color: Colors.blue)),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red),
                                      onPressed: () {
                                        FirebaseFirestore.instance
                                            .collection("users")
                                            .doc(userId)
                                            .collection("groups")
                                            .doc(groupId)
                                            .delete();
                                        Navigator.pop(context);
                                      },
                                      child: const Text("نعم"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addGroup,
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// ==========================
/// شاشة الأصناف
/// ==========================
class ItemsScreen extends StatefulWidget {
  final String groupId;
  const ItemsScreen({super.key, required this.groupId});
  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final userId = "demoUser";
  List<bool> selected = []; // قائمة لحفظ حالة التحديد
  bool selectAll = false; // حالة زر تحديد الكل

  Future<void> addItem() async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("groups")
        .doc(widget.groupId)
        .collection("items")
        .add({
      "name": "صنف جديد",
      "status": "كافي",
      "place": "",
      "qty": 0,
      "price": 0.0,
      "imageUrl": "",
    });
  }

  Future<void> updateItem(String docId, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("groups")
        .doc(widget.groupId)
        .collection("items")
        .doc(docId)
        .update(data);
  }

  Future<void> deleteItem(String docId) async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("groups")
        .doc(widget.groupId)
        .collection("items")
        .doc(docId)
        .delete();
  }

  Future<String?> uploadImage(String docId) async {
    final picker = ImagePicker();
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("اختر مصدر الصورة"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text("📷 الكاميرا"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text("📂 المعرض"),
          ),
        ],
      ),
    );
    if (source == null) return null;
    final picked = await picker.pickImage(source: source);
    if (picked == null) return null;
    final file = File(picked.path);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child("users/$userId/groups/${widget.groupId}/images/$docId.jpg");
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      Navigator.pop(context);
      return url;
    } catch (e) {
      Navigator.pop(context);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (widget.groupId == "cook")
              Image.asset("assets/images/groups/cook.png",
                  width: 36, height: 36),
            if (widget.groupId == "cleaning")
              Image.asset("assets/images/groups/clean.png",
                  width: 36, height: 36),
            if (widget.groupId == "tools")
              Image.asset("assets/images/groups/tools.png",
                  width: 36, height: 36),
            if (widget.groupId == "health")
              Image.asset("assets/images/groups/health.png",
                  width: 36, height: 36),
            const SizedBox(width: 8),
            Text(
              widget.groupId == "cook"
                  ? "أصناف للطبـاخ"
                  : widget.groupId == "cleaning"
                      ? "أصناف للتنظيف"
                      : widget.groupId == "tools"
                          ? "أصناف للأدوات"
                          : widget.groupId == "health"
                              ? "أصناف للصحة والعناية"
                              : "أصناف",
            ),
          ],
        ),
        actions: [
          // زر تحديد الكل
          IconButton(
            icon: Icon(
                selectAll ? Icons.check_box : Icons.check_box_outline_blank),
            tooltip: "تحديد الكل",
            onPressed: () {
              setState(() {
                selectAll = !selectAll;
                for (int i = 0; i < selected.length; i++) {
                  selected[i] = selectAll;
                }
              });
            },
          ),

          // زر حذف المحدد مع التحذير
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: "حذف المحدد",
                onPressed: selected.contains(true)
                    ? () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text("تأكيد الحذف"),
                            content: const Text(
                                "هل أنت متأكد أنك تريد حذف الأصناف المحددة؟"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("لا",
                                    style: TextStyle(color: Colors.blue)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                onPressed: () async {
                                  final snapshot = await FirebaseFirestore
                                      .instance
                                      .collection("users")
                                      .doc(userId)
                                      .collection("groups")
                                      .doc(widget.groupId)
                                      .collection("items")
                                      .get();
                                  for (int i = selected.length - 1;
                                      i >= 0;
                                      i--) {
                                    if (selected[i]) {
                                      final docId = snapshot.docs[i].id;
                                      await deleteItem(docId);
                                    }
                                  }
                                  setState(() {
                                    selected = List.generate(
                                        selected.length, (_) => false);
                                    selectAll = false;
                                  });
                                  Navigator.pop(context);
                                },
                                child: const Text("نعم"),
                              ),
                            ],
                          ),
                        );
                      }
                    : null,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // الهيدر
          // الهيدر
          // الهيدر
          Container(
            color: Colors.grey.shade200,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              children: [
                // ... محتويات الهيدر
              ],
            ),
          ), // ← انتبه لهذا الفاصلة والقوس
// هنا يبدأ Expanded

          // القائمة
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(userId)
                  .collection("groups")
                  .doc(widget.groupId)
                  .collection("items")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("لا توجد أصناف حالياً"));
                }

                final docs = snapshot.data!.docs;
                if (selected.length != docs.length) {
                  selected = List.generate(docs.length, (_) => false);
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final item = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          children: [
                            // Checkbox للتحديد
                            SizedBox(
                              width: 40,
                              child: Checkbox(
                                value: selected[index],
                                onChanged: (val) {
                                  setState(() {
                                    selected[index] = val ?? false;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 6),

                            // صورة
                            GestureDetector(
                              onTap: () {
                                if (item["imageUrl"] != null &&
                                    item["imageUrl"].toString().isNotEmpty) {
                                  showDialog(
                                    context: context,
                                    builder: (_) => Dialog(
                                      child: InteractiveViewer(
                                        child: Image.network(item["imageUrl"],
                                            fit: BoxFit.contain),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  width: 50,
                                  height: 50,
                                  child: item["imageUrl"] != null &&
                                          item["imageUrl"].toString().isNotEmpty
                                      ? Image.network(item["imageUrl"],
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _placeholder())
                                      : _placeholder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // اسم الصنف
                            Expanded(
                              child: Text(
                                item["name"] ?? "",
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            // الحالات
                            Expanded(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildStatusCheckbox(
                                      item, docId, "ناقص", Colors.red),
                                  _buildStatusCheckbox(
                                      item, docId, "متوسط", Colors.orange),
                                  _buildStatusCheckbox(
                                      item, docId, "كافي", Colors.green),
                                ],
                              ),
                            ),

                            // الأدوات
                            SizedBox(
                              width: 50,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.sticky_note_2, // أيقونة النوت
                                  color: Colors.amber, // اللون الأصفر
                                ),
                                tooltip: "ملاحظات",
                                onPressed: () {
                                  final placeController = TextEditingController(
                                      text: item["place"]);
                                  final qtyController = TextEditingController(
                                    text: (item["qty"] != null &&
                                            item["qty"] != 0)
                                        ? item["qty"].toString()
                                        : "",
                                  );
                                  final priceController = TextEditingController(
                                    text: (item["price"] != null &&
                                            item["price"] != 0.0)
                                        ? item["price"].toString()
                                        : "",
                                  );
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: Text("ملاحظات ${item["name"]}"),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                              controller: placeController,
                                              decoration: const InputDecoration(
                                                  labelText: "📍 المكان")),
                                          TextField(
                                              controller: qtyController,
                                              decoration: const InputDecoration(
                                                  labelText: "📦 الكمية"),
                                              keyboardType:
                                                  TextInputType.number),
                                          TextField(
                                              controller: priceController,
                                              decoration: const InputDecoration(
                                                  labelText: "💰 السعر"),
                                              keyboardType:
                                                  TextInputType.number),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text("إلغاء")),
                                        ElevatedButton(
                                          onPressed: () {
                                            updateItem(docId, {
                                              "place": placeController.text,
                                              "qty": int.tryParse(
                                                      qtyController.text) ??
                                                  0,
                                              "price": double.tryParse(
                                                      priceController.text) ??
                                                  0.0,
                                            });
                                            Navigator.pop(context);
                                          },
                                          child: const Text("حفظ"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(
                              width: 50,
                              child: IconButton(
                                icon:
                                    const Icon(Icons.edit, color: Colors.blue),
                                tooltip: "تعديل الاسم/الصورة",
                                onPressed: () {
                                  final nameController =
                                      TextEditingController(text: item["name"]);
                                  String? tempImageUrl = item["imageUrl"];
                                  showDialog(
                                    context: context,
                                    builder: (context) => StatefulBuilder(
                                      builder: (context, setState) =>
                                          AlertDialog(
                                        title: const Text("تعديل الصنف"),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextField(
                                                controller: nameController,
                                                decoration:
                                                    const InputDecoration(
                                                        labelText:
                                                            "📝 اسم الصنف")),
                                            const SizedBox(height: 10),
                                            ElevatedButton.icon(
                                              onPressed: () async {
                                                showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => const Center(
                                                      child:
                                                          CircularProgressIndicator()),
                                                );
                                                final url =
                                                    await uploadImage(docId);
                                                Navigator.pop(context);
                                                if (url != null) {
                                                  setState(() {
                                                    tempImageUrl = url;
                                                  });
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(const SnackBar(
                                                          content: Text(
                                                              "✅ تم تغيير الصورة بنجاح")));
                                                } else {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(const SnackBar(
                                                          content: Text(
                                                              "⚠️ فشل رفع الصورة")));
                                                }
                                              },
                                              icon: const Icon(Icons.image),
                                              label: const Text("تغيير الصورة"),
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text("إلغاء")),
                                          ElevatedButton(
                                            onPressed: () {
                                              updateItem(docId, {
                                                "name": nameController.text,
                                                "imageUrl": tempImageUrl ?? "",
                                              });
                                              Navigator.pop(context);
                                            },
                                            child: const Text("حفظ"),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addItem,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: Colors.blue.shade50,
      child: const Center(
        child: Text("eBook",
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatusCheckbox(
      Map<String, dynamic> item, String docId, String status, Color color) {
    return Checkbox(
      activeColor: color,
      value: item["status"] == status,
      onChanged: (val) {
        updateItem(docId, {"status": status});
      },
    );
  }
}

class _StatusCircle extends StatelessWidget {
  final Color color;
  const _StatusCircle({required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
