import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/order_repository.dart';

/// Форма создания нового заказа на уборку.
class OrderFormSheet extends StatefulWidget {
  final OrderRepository repository;

  const OrderFormSheet({super.key, required this.repository});

  @override
  State<OrderFormSheet> createState() => _OrderFormSheetState();
}

class _OrderFormSheetState extends State<OrderFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _clientId = TextEditingController();
  final _serviceType = TextEditingController(text: 'Стандартная уборка');
  final _address = TextEditingController();
  final _price = TextEditingController(text: '1500');
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.repository.create(
        clientId: _clientId.text.trim(),
        serviceType: _serviceType.text.trim(),
        address: _address.text.trim(),
        price: double.tryParse(_price.text.replaceAll(',', '.')) ?? 0,
        scheduledAt:
            DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e'),
            backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Новый заказ',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _field(_clientId, 'ID клиента', Icons.people_outline),
              const SizedBox(height: 12),
              _field(_serviceType, 'Тип уборки', Icons.cleaning_services),
              const SizedBox(height: 12),
              _field(_address, 'Адрес', Icons.location_on_outlined),
              const SizedBox(height: 12),
              _field(_price, 'Цена (₽)', Icons.payments_outlined,
                  keyboard: TextInputType.number),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Создать заказ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon,
      {TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Заполните поле' : null,
    );
  }
}