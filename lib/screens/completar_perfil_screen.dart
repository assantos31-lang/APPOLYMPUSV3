import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CompletarPerfilScreen extends StatefulWidget {
  const CompletarPerfilScreen({super.key});

  @override
  State<CompletarPerfilScreen> createState() => _CompletarPerfilScreenState();
}

class _CompletarPerfilScreenState extends State<CompletarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();
  final _dataNascimentoController = TextEditingController();
  bool _isLoading = false;

  Future<void> _salvarPerfil() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;

      await Supabase.instance.client.from('profiles').update({
        // Aqui estão as colunas que você tem na tabela profiles
        'peso': double.tryParse(_pesoController.text.replaceAll(',', '.')),
        'altura': double.tryParse(_alturaController.text.replaceAll(',', '.')),
        'data_nascimento': _dataNascimentoController.text,
        'profile_completed':
            true, // Marcamos como concluído para ele não voltar aqui
      }).eq('user_id', userId);

      if (mounted) {
        // Após salvar, manda para a Home do Atleta
        Navigator.pushReplacementNamed(context, '/home_atleta');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erro ao salvar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF23446b), Color(0xFF162a44)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 60),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(Icons.assignment_ind,
                    size: 80, color: Color(0xFFd4af37)),
                const SizedBox(height: 20),
                const Text(
                  "BEM-VINDO AO OLYMPUS",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const Text(
                  "Complete seus dados para continuar",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 40),
                _buildInput(_pesoController, "Peso (kg)", Icons.monitor_weight),
                const SizedBox(height: 15),
                _buildInput(
                    _alturaController, "Altura (ex: 1.80)", Icons.height),
                const SizedBox(height: 15),
                _buildInput(_dataNascimentoController,
                    "Data de Nascimento (AAAA-MM-DD)", Icons.calendar_today),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _salvarPerfil,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFd4af37)),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Color(0xFF162a44))
                        : const Text("FINALIZAR PERFIL",
                            style: TextStyle(
                                color: Color(0xFF162a44),
                                fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(
      TextEditingController controller, String label, IconData icon) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: const Color(0xFFd4af37)),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
    );
  }
}
