import 'package:flutter/material.dart';
import '../Services/auth_service.dart';
import 'package:hotel_sinahi/utils/themes/theme.dart';

class ConfirmCodeDialog extends StatefulWidget {
  final String email;

  const ConfirmCodeDialog({super.key, required this.email});

  @override
  State<ConfirmCodeDialog> createState() => _ConfirmCodeDialogState();
}

class _ConfirmCodeDialogState extends State<ConfirmCodeDialog> {
  final TextEditingController _codeController = TextEditingController();
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);

    final auth = AuthService();
    final ok = await auth.confirmUser(widget.email, _codeController.text.trim());

    setState(() => _loading = false);

    if (!mounted) return;

    if (ok == true) {
      final messenger = ScaffoldMessenger.of(context);
      final snackBarController = messenger.showSnackBar(
        const SnackBar(
          content: Text("Cuenta confirmada con éxito"),
          duration: Duration(seconds: 2),
        ),
      );
      // Capturar el contexto del Navigator padre antes de cerrar el diálogo
      final parentContext = Navigator.of(context).context;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Código incorrecto")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFECE3CE), // beigeLight
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        "Confirmar cuenta",
        style: AppTheme.lightTheme.textTheme.titleLarge,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Hemos enviado un código a tu correo.\nIngresa el código para activar tu cuenta.",
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: "Código de verificación",
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _confirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F6F52),
          ),
          child:
          _loading ? const CircularProgressIndicator() : const Text("Confirmar"),
        ),
      ],
    );
  }
}
