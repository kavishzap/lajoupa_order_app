import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;

import '../../features/company/data/models/company_model.dart';
import '../../features/order/data/models/order_line_item_model.dart';
import '../../features/order/data/models/order_model.dart';
import '../utils/currency_formatter.dart';
import 'receipt_image_loader.dart';

class ReceiptBuilder {
  ReceiptBuilder._();

  static const _codeTable = 'CP1252';
  static const _baseStyle = PosStyles(codeTable: _codeTable);
  static const _centerStyle = PosStyles(
    align: PosAlign.center,
    codeTable: _codeTable,
  );
  static const _centerBoldStyle = PosStyles(
    align: PosAlign.center,
    bold: true,
    codeTable: _codeTable,
  );

  static CapabilityProfile? _cachedProfile;
  static Future<CapabilityProfile> _profile() async {
    return _cachedProfile ??= await CapabilityProfile.load();
  }

  static Future<Generator> _generator() async {
    final profile = await _profile();
    return Generator(PaperSize.mm80, profile);
  }

  static List<int> _initGenerator(Generator generator) {
    return [
      ...generator.reset(),
      ...generator.setGlobalCodeTable(_codeTable),
    ];
  }

  static Future<List<int>> buildOrderReceipt(
    OrderModel order, {
    CompanyModel? company,
  }) async {
    final generator = await _generator();
    final bytes = <int>[];

    bytes.addAll(_initGenerator(generator));
    bytes.addAll(await _header(generator, company));
    bytes.addAll(_billInfo(
      generator,
      table: order.table,
      name: order.reference,
    ));
    bytes.addAll(generator.hr());
    bytes.addAll(_resetTextStyle(generator));
    bytes.addAll(_orderBlock(
      generator,
      order,
      totalLabel: 'TOTAL',
    ));
    bytes.addAll(generator.hr());
    bytes.addAll(_footer(generator));

    return bytes;
  }

  /// Keeps Latin-1 characters like è, é, ñ; replaces unsupported Unicode.
  static String _safeText(String value) {
    return value
        .replaceAll('\u2014', '-')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2026', '...')
        .replaceAll('\u2022', '*')
        .replaceAll('\u20A8', 'Rs')
        .replaceAll('\u20AC', 'EUR')
        .replaceAll('\u00A3', 'GBP')
        .replaceAll(RegExp(r'[^\u0000-\u00FF]'), '?');
  }

  static PosStyles _withBase(PosStyles styles) {
    return styles.copyWith(codeTable: _codeTable);
  }

  /// ESC/POS pulse for a cash drawer on the printer's RJ11 kick port.
  static Future<List<int>> buildOpenDrawer() async {
    final generator = await _generator();
    return generator.drawer();
  }

  static Future<List<int>> buildCompiledBillReceipt({
    required List<OrderModel> orders,
    required String table,
    required String customerName,
    required double total,
    CompanyModel? company,
  }) async {
    final generator = await _generator();
    final bytes = <int>[];

    bytes.addAll(_initGenerator(generator));
    bytes.addAll(await _header(
      generator,
      company,
      title: 'Compiled Bill',
    ));
    bytes.addAll(_billInfo(
      generator,
      table: table,
      name: customerName,
    ));
    bytes.addAll(generator.hr());

    for (var index = 0; index < orders.length; index++) {
      bytes.addAll(_resetTextStyle(generator));
      bytes.addAll(_orderBlock(generator, orders[index]));
      if (index < orders.length - 1) {
        bytes.addAll(generator.feed(1));
        bytes.addAll(generator.hr());
      }
    }

    bytes.addAll(generator.hr());
    bytes.addAll(_amountRow(generator, label: 'GRAND TOTAL', amount: total));
    bytes.addAll(_footer(generator));

    return bytes;
  }

  static List<int> _billInfo(
    Generator generator, {
    required String table,
    required String name,
  }) {
    final printedAt = _formatPrintedAt(DateTime.now());

    return [
      ...generator.row([
        PosColumn(
          text: 'Table: ${_safeText(table)}',
          width: 12,
          styles: _baseStyle,
        ),
      ], multiLine: false),
      ...generator.row([
        PosColumn(
          text: 'Name: ${_safeText(name)}',
          width: 12,
          styles: _baseStyle,
        ),
      ], multiLine: false),
      ...generator.row([
        PosColumn(
          text: 'Date: $printedAt',
          width: 12,
          styles: _baseStyle,
        ),
      ], multiLine: false),
    ];
  }

  static List<int> _orderBlock(
    Generator generator,
    OrderModel order, {
    String totalLabel = 'Order total',
  }) {
    return [
      ...generator.text(
        _safeText(order.orderNumber),
        styles: _withBase(const PosStyles(bold: true)),
      ),
      ..._lineItems(generator, order.items),
      ..._amountRow(
        generator,
        label: totalLabel,
        amount: order.orderTotal,
      ),
    ];
  }

  static List<int> _lineItems(
    Generator generator,
    List<OrderLineItemModel> items,
  ) {
    final bytes = <int>[];

    for (final item in items) {
      bytes.addAll(generator.row([
        PosColumn(
          text: _safeText('${item.productName} x${item.quantity}'),
          width: 8,
          styles: _baseStyle,
        ),
        PosColumn(
          text: CurrencyFormatter.format(item.computedLineTotal),
          width: 4,
          styles: _withBase(const PosStyles(align: PosAlign.right)),
        ),
      ]));

      if (item.specialInstructions.isNotEmpty) {
        bytes.addAll(generator.text(
          _safeText('  Note: ${item.specialInstructions}'),
          styles: _baseStyle,
        ));
      }

      for (final addon in item.addOns) {
        final totalQty = addon.quantity * item.quantity;
        final totalPrice = addon.lineTotal * item.quantity;
        bytes.addAll(generator.row([
          PosColumn(
            text: _safeText('  + ${addon.name} x$totalQty'),
            width: 8,
            styles: _baseStyle,
          ),
          PosColumn(
            text: CurrencyFormatter.format(totalPrice),
            width: 4,
            styles: _withBase(const PosStyles(align: PosAlign.right)),
          ),
        ]));
      }
    }

    return bytes;
  }

  static List<int> _amountRow(
    Generator generator, {
    required String label,
    required double amount,
  }) {
    return generator.row([
      PosColumn(
        text: label,
        width: 7,
        styles: _withBase(const PosStyles(bold: true)),
      ),
      PosColumn(
        text: CurrencyFormatter.format(amount),
        width: 5,
        styles: _withBase(const PosStyles(
          align: PosAlign.right,
          bold: true,
        )),
      ),
    ]);
  }

  static Future<List<int>> _header(
    Generator generator,
    CompanyModel? company, {
    String title = 'Order Receipt',
  }) async {
    final bytes = <int>[];

    if (company != null) {
      final logoPrinted = await _appendLogo(generator, bytes, company);

      if (!logoPrinted && company.companyUsername.isNotEmpty) {
        bytes.addAll(generator.text(
          _safeText(company.companyUsername),
          styles: _centerBoldStyle,
        ));
      }

      final address = company.address?.trim();
      if (address != null && address.isNotEmpty) {
        bytes.addAll(generator.text(
          _safeText(address),
          styles: _centerStyle,
        ));
      }

      if (logoPrinted && company.companyUsername.isNotEmpty) {
        bytes.addAll(generator.text(
          _safeText(company.companyUsername),
          styles: _centerBoldStyle,
        ));
      }
    }

    bytes.addAll(generator.text(
      title,
      styles: _centerStyle,
    ));
    bytes.addAll(generator.hr());

    return bytes;
  }

  static Future<bool> _appendLogo(
    Generator generator,
    List<int> bytes,
    CompanyModel company,
  ) async {
    try {
      final raw = await ReceiptImageLoader.loadBytes(company.companyLogo);
      if (raw == null) return false;

      final img.Image? image = ReceiptImageLoader.prepareForPrint(raw);
      if (image == null) return false;

      bytes.addAll(
        List<int>.from(
          generator.imageRaster(image, align: PosAlign.center),
        ),
      );
      bytes.addAll(generator.feed(1));
      return true;
    } catch (_) {
      return false;
    }
  }

  static String _formatPrintedAt(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  static List<int> _resetTextStyle(Generator generator) {
    return generator.setStyles(_withBase(const PosStyles(
      bold: false,
      height: PosTextSize.size1,
      width: PosTextSize.size1,
      align: PosAlign.left,
    )));
  }

  static List<int> _footer(Generator generator) {
    return [
      ...generator.feed(1),
      ...generator.text(
        'Thank you!',
        styles: _centerStyle,
      ),
      ...generator.feed(1),
      ...generator.text(
        'System Powered by Mojhoa Automations Ltd',
        styles: _withBase(const PosStyles(
          align: PosAlign.center,
          fontType: PosFontType.fontB,
        )),
      ),
      ...generator.feed(2),
      ...generator.cut(),
      // Pulse the cash drawer connected to the printer's RJ11 kick port.
      ...generator.drawer(),
    ];
  }
}
