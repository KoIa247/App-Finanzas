import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'comunes.dart';
import 'marca.dart';

/// Pinta carga, error y contenido sin repetir el mismo `when` en cada pantalla.
extension VistaAsincrona<T> on AsyncValue<T> {
  Widget vista(
    Widget Function(T datos) constructor, {
    VoidCallback? alReintentar,
    double altoCarga = 160,
  }) {
    return when(
      data: constructor,
      loading: () => SizedBox(
        height: altoCarga,
        child: const Center(child: RanaCargando(tamanio: 30)),
      ),
      error: (e, _) => Builder(
        builder: (context) => Vacio(
          titulo: L10n.of(context).errCargar,
          detalle: e.toString(),
          icono: Icons.cloud_off_outlined,
          accion: alReintentar == null
              ? null
              : OutlinedButton(
                  onPressed: alReintentar,
                  child: Text(L10n.of(context).errReintentar),
                ),
        ),
      ),
    );
  }
}
