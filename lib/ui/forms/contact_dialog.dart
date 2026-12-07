import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// نتيجة نافذة إضافة/تعديل تاجر أو مورد
class ContactData {
  final String name, phone, notes;
  const ContactData(this.name, this.phone, this.notes);
}

Future<ContactData?> showContactDialog(
  BuildContext context, {
  required String title,
  String name = '',
  String phone = '',
  String notes = '',
}) {
  final n = TextEditingController(text: name);
  final p = TextEditingController(text: phone);
  final o = TextEditingController(text: notes);
  final key = GlobalKey<FormState>();
  return showModalBottomSheet<ContactData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.navy2,
    showDragHandle: true,
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
      child: Form(
        key: key,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold)),
          const SizedBox(height: 16),
          TextFormField(
            controller: n,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) => (v ?? '').trim().isEmpty ? 'اكتب الاسم' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: p,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'رقم الموبايل (للواتساب)', prefixIcon: Icon(Icons.phone_outlined)),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: o,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'ملاحظات', prefixIcon: Icon(Icons.notes)),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              if (!key.currentState!.validate()) return;
              Navigator.pop(c, ContactData(n.text.trim(), p.text.trim(), o.text.trim()));
            },
            child: const Text('حفظ'),
          ),
        ]),
      ),
    ),
  );
}
