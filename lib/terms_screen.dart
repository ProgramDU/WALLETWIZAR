import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Términos y Condiciones')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: const Text(
                  '''
Bienvenido a Wallet Wizard.

Al utilizar esta aplicación, aceptas los siguientes términos y condiciones:

1. Tus datos serán utilizados solo para el control de gastos.
2. No nos hacemos responsables de decisiones financieras tomadas a partir de la app.
3. Wallet Wizard es una herramienta para el registro, análisis y seguimiento de gastos e ingresos personales. No sustituye asesoría financiera profesional.
4. Toda la información ingresada por el usuario se almacena de forma segura y se utiliza únicamente con fines de funcionamiento de la aplicación. No compartimos, vendemos ni cedemos sus datos a terceros sin su consentimiento.
5. El usuario es responsable de la veracidad de los datos ingresados y de las decisiones financieras que tome con base en la información que muestre la aplicación.
6. Wallet Wizard no garantiza la disponibilidad continua de la aplicación, pudiendo suspender el servicio temporalmente por mantenimiento o actualizaciones.
7. Seguridad de la cuenta: El usuario debe mantener la confidencialidad de sus credenciales y es responsable de cualquier actividad realizada en su cuenta.
8. La aplicación puede actualizarse periódicamente para mejorar sus funciones, corregir errores o modificar sus términos de uso.
9. Al presionar el botón “Acepto” usted confirma que ha leído y comprendido estos términos y que acepta cumplir con ellos.
                  ''',
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Acepto'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}