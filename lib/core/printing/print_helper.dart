import 'dart:io';

import 'package:flutter/material.dart';

import '../../features/order/data/models/order_model.dart';
import 'printer_picker_sheet.dart';
import 'thermal_printer_service.dart';

Future<void> printOrderReceipt(BuildContext context, OrderModel order) {
  return _printWithPicker(
    context,
    onPrint: () => ThermalPrinterService.instance.printOrder(order),
    successMessage: '${order.orderNumber} sent to printer',
  );
}

Future<void> printCompiledBillReceipt(
  BuildContext context, {
  required List<OrderModel> orders,
  required String table,
  required String customerName,
  required double total,
}) {
  return _printWithPicker(
    context,
    onPrint: () => ThermalPrinterService.instance.printCompiledBill(
      orders: orders,
      table: table,
      customerName: customerName,
      total: total,
    ),
    successMessage: 'Compiled bill sent to printer',
  );
}

Future<void> openCashDrawer(BuildContext context) {
  return _printWithPicker(
    context,
    onPrint: () => ThermalPrinterService.instance.openCashDrawer(),
    successMessage: 'Cash drawer opened',
  );
}

Future<void> showPrinterSetup(BuildContext context) async {
  final selected = await showPrinterPickerSheet(context);
  if (selected == null || !context.mounted) return;

  final connected =
      await ThermalPrinterService.instance.connectSavedOr(selected);
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        connected
            ? 'Connected to ${selected.name}'
            : 'Could not connect to ${selected.name}',
      ),
    ),
  );
}

Future<void> _printWithPicker(
  BuildContext context, {
  required Future<void> Function() onPrint,
  required String successMessage,
}) async {
  if (!Platform.isAndroid && !Platform.isIOS) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Printing is supported on Android and iOS devices.'),
      ),
    );
    return;
  }

  final service = ThermalPrinterService.instance;
  var printer = await service.loadSavedPrinter();

  if (printer == null) {
    if (!context.mounted) return;
    printer = await showPrinterPickerSheet(context);
    if (printer == null) return;

    final connected = await service.connectSavedOr(printer);
    if (!connected) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not connect to ${printer.name}')),
      );
      return;
    }
  } else {
    final connected = await service.connect(printer);
    if (!connected) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not connect to ${printer.name}')),
      );
      return;
    }
  }

  if (!context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    await onPrint();
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(successMessage)),
    );
  } on ThermalPrinterException catch (e) {
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
  } catch (e) {
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not print: $e')),
    );
  }
}
