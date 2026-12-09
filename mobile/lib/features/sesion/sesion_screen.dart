import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../widgets/boton_tema.dart';
import 'sesion_controller.dart';

/// Pantalla de identificación del productor mediante su código.
class SesionScreen extends ConsumerStatefulWidget {
  const SesionScreen({super.key});

  @override
  ConsumerState<SesionScreen> createState() => _SesionScreenState();
}

class _SesionScreenState extends ConsumerState<SesionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _ingresar() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _enviando = true;
      _error = null;
    });

    final notifier = ref.read(sesionProvider.notifier);
    final exito = await notifier.ingresar(_codigo.text);
    if (!mounted) return;

    if (!exito) {
      final estado = ref.read(sesionProvider);
      setState(() {
        _enviando = false;
        _error = estado.hasError
            ? mensajeError(estado.error!)
            : 'No se pudo iniciar la sesión.';
      });
      return;
    }

    setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colores.primaryContainer,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            Icons.agriculture,
                            size: 48,
                            color: colores.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'AgroAcopio',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colores.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Consulta tus lotes, tu cuenta y los precios del acopio.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: colores.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Código de productor',
                          style: tema.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _codigo,
                          enabled: !_enviando,
                          autofocus: false,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.done,
                          autocorrect: false,
                          enableSuggestions: false,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[A-Za-z0-9\-]'),
                            ),
                            _MayusculasFormatter(),
                          ],
                          decoration: const InputDecoration(
                            hintText: 'PROD-00001',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(),
                            helperText: 'Tu código aparece en tu carné o comprobante de acopio.',
                          ),
                          onFieldSubmitted: (_) => _ingresar(),
                          validator: (valor) {
                            if ((valor ?? '').trim().isEmpty) {
                              return 'Escribe tu código de productor';
                            }
                            return null;
                          },
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colores.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 20,
                                  color: colores.onErrorContainer,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      color: colores.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _enviando ? null : _ingresar,
                          icon: _enviando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.login),
                          label: Text(_enviando ? 'Consultando…' : 'Ingresar'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No necesitas contraseña: el código identifica tu cuenta '
                          'ante el centro de acopio.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: colores.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(top: 4, right: 4, child: BotonTema()),
          ],
        ),
      ),
    );
  }
}

/// Convierte lo escrito a mayúsculas sin alterar la posición del cursor.
class _MayusculasFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final texto = newValue.text.toUpperCase();
    if (texto == newValue.text) return newValue;
    return newValue.copyWith(
      text: texto,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}
