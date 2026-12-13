import 'package:expense_tracker/components/load_error.dart';
import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:expense_tracker/db/app_db.dart';
import 'package:expense_tracker/model/payment_method.dart';
import 'package:expense_tracker/screens/payment_methods/empty_payment_method.dart';
import 'package:expense_tracker/screens/payment_methods/payment_method_dialog.dart';
import 'package:expense_tracker/screens/payment_methods/payment_method_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_logs/flutter_logs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  late Future<List<PaymentMethod>> _paymentMethodsFuture;
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _paymentMethodsFuture = _fetchPaymentMethods();
  }

  Future<List<PaymentMethod>> _fetchPaymentMethods() async {
    final rows = await AppDatabase.getAllPaymentMethods();
    return rows.map(PaymentMethod.fromMap).toList(growable: false);
  }

  void _reload() {
    setState(() {
      _paymentMethodsFuture = _fetchPaymentMethods();
    });
  }

  Future<void> _addPaymentMethod() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const AddPaymentMethodDialog(),
    );
    if (name == null || !mounted) {
      return;
    }

    try {
      await AppDatabase.insertPaymentMethod(name);
      if (!mounted) {
        return;
      }
      _reload();
      _showMessage('Payment method added.');
    } on DatabaseException catch (error) {
      if (mounted) {
        _showMessage('Could not add payment method: $error');
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        _showMessage('Could not add payment method: $error');
      }
    }
  }

  Future<void> _deletePaymentMethod(PaymentMethod method) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText(
          'Delete payment method?',
          size: AppTextSize.large,
          fontWeight: FontWeight.w700,
        ),
        content: AppText(
          'Delete ${method.name}? This cannot be undone. Methods linked to '
          'existing expenses cannot be deleted.',
          size: AppTextSize.medium,
        ),
        actions: [
          AppButtonConfig.getSecondaryButton(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
          ),
          AppButtonConfig.getPrimaryButton(
            label: 'Delete',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() {
      _deletingIds.add(method.id);
    });
    try {
      final deleted = await AppDatabase.deletePaymentMethod(method.id);
      if (!mounted) {
        return;
      }
      if (deleted) {
        _reload();
        _showMessage('Payment method deleted.');
      } else {
        _showMessage('This payment method no longer exists.');
        _reload();
      }
    } on DatabaseException catch (error) {
      if (mounted) {
        if (!kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS)) {
          try {
            await FlutterLogs.logThis(
              tag: 'PaymentMethodsScreen',
              subTag: 'deletePaymentMethod',
              logMessage: 'DatabaseException',
              exception: error,
              level: LogLevel.ERROR,
            );
          } catch (loggingError) {
            debugPrint('Error logging DatabaseException: $loggingError');
          }
        } else {
          debugPrint('DatabaseException while deleting payment method: $error');
        }
        _showMessage(
          'Pls delete all associated expenses before deleting this payment method!',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(method.id);
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            message,
            size: AppTextSize.medium,
            color: Colors.white,
          ),
          backgroundColor: Colors.black,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 16, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Manage your ways to pay',
                        size: AppTextSize.small,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        'Payment Methods',
                        size: AppTextSize.extraLarge,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                AppButtonConfig.getPrimaryButton(
                  label: 'Add method',
                  onPressed: _addPaymentMethod,
                  height: 40,
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<PaymentMethod>>(
              future: _paymentMethodsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                }
                if (snapshot.hasError) {
                  return LoadError(error: snapshot.error!, onRetry: _reload);
                }

                final methods = snapshot.data ?? const <PaymentMethod>[];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    AppText(
                      '${methods.length} ${methods.length == 1 ? 'method' : 'methods'}',
                      size: AppTextSize.small,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 14),
                    if (methods.isEmpty)
                      const EmptyPaymentMethods()
                    else
                      ...methods.map(
                        (method) => PaymentMethodTile(
                          method: method,
                          isDeleting: _deletingIds.contains(method.id),
                          onDelete: () => _deletePaymentMethod(method),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
