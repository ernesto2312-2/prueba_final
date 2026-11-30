import 'package:flutter/material.dart';

/// Root de la aplicación del productor.
///
/// En esta etapa solo se valida la infraestructura base: tema Material 3
/// alineado con la identidad visual de AgroAcopio y sin datos simulados.
/// Las pantallas funcionales se incorporan en la ETAPA 5.
class AgroAcopioApp extends StatelessWidget {
  const AgroAcopioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroAcopio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: Scaffold(
        appBar: AppBar(title: Text('AgroAcopio')),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Aplicación del productor: infraestructura base lista. '
              'Las funcionalidades se incorporan en la ETAPA 5.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
