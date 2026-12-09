import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/errores.dart';
import '../../core/formato.dart';
import '../../data/remote/agro_remote_data_source.dart';
import '../../models/domain.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_vacio.dart';
import '../panel/panel_controller.dart';

/// Formulario para anunciar una entrega de producto.
///
/// Solo recoge los datos que el servidor exige; el estado, el código del lote
/// y las validaciones definitivas se generan en PocketBase.
class AnunciarLoteScreen extends ConsumerStatefulWidget {
  const AnunciarLoteScreen({super.key});

  @override
  ConsumerState<AnunciarLoteScreen> createState() => _AnunciarLoteScreenState();
}

class _AnunciarLoteScreenState extends ConsumerState<AnunciarLoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController();
  final _picker = ImagePicker();

  Producto? _producto;
  DateTime _fechaPrevista = _manana();
  final List<ArchivoFoto> _fotos = [];
  bool _enviando = false;
  String? _error;

  static DateTime _manana() {
    final ahora = DateTime.now();
    return DateTime(
      ahora.year,
      ahora.month,
      ahora.day,
    ).add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fechaPrevista.isBefore(hoy) ? hoy : _fechaPrevista,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      helpText: 'Fecha prevista de entrega',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (elegida != null) setState(() => _fechaPrevista = elegida);
  }

  Future<void> _agregarFotos() async {
    if (_fotos.length >= 3) return;
    try {
      final imagenes = await _picker.pickMultiImage(
        limit: 3 - _fotos.length,
        imageQuality: 70,
        maxWidth: 1280,
      );
      if (imagenes.isEmpty || !mounted) return;
      final nuevas = imagenes
          .take(3 - _fotos.length)
          .map((imagen) => ArchivoFoto(ruta: imagen.path, nombre: imagen.name))
          .toList(growable: false);
      setState(() => _fotos.addAll(nuevas));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudieron cargar las fotos: ${mensajeError(error)}',
          ),
        ),
      );
    }
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final producto = _producto;
    if (producto == null) return;
    if (ref.read(sinConexionProvider)) {
      setState(() {
        _error = 'Necesitas conexión con el servidor para anunciar el lote.';
      });
      return;
    }

    final cantidad = double.tryParse(_cantidad.text.replaceAll(',', '.'));
    if (cantidad == null || cantidad <= 0) {
      setState(() => _error = 'La cantidad debe ser mayor que cero.');
      return;
    }

    setState(() {
      _enviando = true;
      _error = null;
    });

    try {
      await ref
          .read(panelProvider.notifier)
          .anunciar(
            producto: producto,
            cantidadEstimada: cantidad,
            fechaPrevista: _fechaIso(_fechaPrevista),
            fotos: _fotos,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lote anunciado correctamente.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = mensajeError(error);
      });
    }
  }

  String _fechaIso(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  @override
  Widget build(BuildContext context) {
    final panel = ref.watch(panelProvider);
    final carga = panel.value;
    final sinConexion = ref.watch(sinConexionProvider);
    final tema = Theme.of(context);

    if (carga == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final datos = carga.datos;
    final productos = datos.productos;

    return Scaffold(
      appBar: AppBar(title: const Text('Anunciar lote')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (sinConexion)
                AvisoSinConexion(
                  actualizadoEn: datos.actualizadoEn,
                  mensaje:
                      'Las acciones que envían datos al servidor están '
                      'deshabilitadas sin conexión.',
                  onReintentar: () =>
                      ref.read(panelProvider.notifier).recargar(),
                ),
              if (productos.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EstadoVacio(
                    icono: Icons.sell_outlined,
                    titulo: 'No hay productos disponibles',
                    mensaje:
                        'El servidor no devolvió productos activos. '
                        'Intenta actualizar.',
                    accion: FilledButton.icon(
                      onPressed: () =>
                          ref.read(panelProvider.notifier).recargar(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualizar'),
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: DropdownButtonFormField<Producto>(
                    initialValue: _producto,
                    decoration: const InputDecoration(
                      labelText: 'Producto',
                      prefixIcon: Icon(Icons.eco_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final producto in productos)
                        DropdownMenuItem(
                          value: producto,
                          child: Text(
                            '${producto.nombre} · ${dinero(producto.precioActual)}/kg',
                          ),
                        ),
                    ],
                    onChanged: _enviando
                        ? null
                        : (producto) => setState(() => _producto = producto),
                    validator: (valor) =>
                        valor == null ? 'Selecciona el producto' : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextFormField(
                    controller: _cantidad,
                    enabled: !_enviando,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Cantidad estimada',
                      suffixText: 'kg',
                      prefixIcon: Icon(Icons.scale_outlined),
                      border: OutlineInputBorder(),
                      helperText:
                          'El peso definitivo se registra en la recepción.',
                    ),
                    validator: (valor) {
                      final numero = double.tryParse(
                        (valor ?? '').replaceAll(',', '.'),
                      );
                      if (numero == null || numero <= 0) {
                        return 'Escribe una cantidad mayor que cero';
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: _enviando ? null : _elegirFecha,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha prevista de entrega',
                        prefixIcon: Icon(Icons.event_outlined),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(fechaDiaTexto(_fechaPrevista)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Fotos (opcional, máximo 3)',
                          style: tema.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        '${_fotos.length}/3',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_fotos.isNotEmpty)
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _fotos.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, indice) {
                        final foto = _fotos[indice];
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(foto.ruta),
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 96,
                                  height: 96,
                                  color:
                                      tema.colorScheme.surfaceContainerHighest,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Material(
                                color: Colors.black54,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _enviando
                                      ? null
                                      : () => setState(
                                          () => _fotos.removeAt(indice),
                                        ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: OutlinedButton.icon(
                    onPressed: _enviando || _fotos.length >= 3
                        ? null
                        : _agregarFotos,
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: const Text('Agregar fotos'),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tema.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 20,
                            color: tema.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: tema.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: FilledButton.icon(
                    onPressed: _enviando || sinConexion ? null : _enviar,
                    icon: _enviando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(_enviando ? 'Enviando…' : 'Anunciar lote'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
