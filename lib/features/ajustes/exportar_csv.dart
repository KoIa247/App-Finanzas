import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/fechas.dart';
import '../../domain/enums.dart';
import '../../domain/exportar.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../movimientos/detalle_movimiento.dart';

/// Arma el CSV con todos los movimientos, de las dos monedas, y abre la hoja
/// de compartir del telefono para mandarlo a Drive, al correo o a Excel.
///
/// El archivo se escribe en la carpeta temporal: es una copia para llevarse,
/// no un respaldo que la app vaya a leer despues.
Future<void> exportarMovimientos(BuildContext context, WidgetRef ref) async {
  final l = L10n.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final caja = context.findRenderObject() as RenderBox?;
  final origen =
      caja == null ? null : caja.localToGlobal(Offset.zero) & caja.size;

  try {
    final movs = await ref.read(daoProvider).movimientos();
    if (movs.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.expVacio)));
      return;
    }
    final cuentas = await ref.read(daoProvider).cuentas();
    final csv = movimientosACsv(
      movs,
      encabezados: [
        l.expFecha,
        l.expHora,
        l.expTipo,
        l.expComercio,
        l.expCategoria,
        l.expSubcategoria,
        l.expMonto,
        l.expMoneda,
        l.expMontoSoles,
        l.expCuenta,
        l.expBanco,
        l.expOrigen,
        l.expNotas,
      ],
      nombreTipo: (t) => nombreTipoMovimiento(l, t),
      nombreFuente: (f) => switch (f) {
        Fuente.email => l.actOrigenCorreo,
        Fuente.manual => l.actOrigenManual,
        _ => f,
      },
      cuentas: {for (final c in cuentas) c.id: c.nombre},
    );

    final dir = await getTemporaryDirectory();
    final archivo = File('${dir.path}/leep-movimientos-${hoyLima()}.csv');
    await archivo.writeAsString(csv, flush: true);

    await SharePlus.instance.share(ShareParams(
      files: [XFile(archivo.path, mimeType: 'text/csv')],
      subject: l.expAsunto,
      sharePositionOrigin: origen,
    ));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.expFallo)));
  }
}
