import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class AtletaCadastroScreen extends StatefulWidget {
  const AtletaCadastroScreen({super.key});

  @override
  State<AtletaCadastroScreen> createState() => _AtletaCadastroScreenState();
}

class _AtletaCadastroScreenState extends State<AtletaCadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();

  String _generatedPassword = '';
  String _selectedGender = 'Masculino';
  String _selectedRole = 'atleta';
  bool _isLoading = false;

  final List<String> _generos = ['Masculino', 'Feminino'];
  final Map<String, String> _cargos = {
    'atleta': 'Atleta',
    'treinador': 'Treinador',
    'admin': 'Administrador',
    'socio': 'Sócio Torcedor',
  };

  @override
  void initState() {
    super.initState();
    _generateRandomPassword();
  }

  void _generateRandomPassword() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    setState(() {
      _generatedPassword =
          List.generate(8, (index) => chars[Random().nextInt(chars.length)])
              .join();
    });
  }

  void _copyToClipboard() {
    final text =
        "Acesso Olympus:\nE-mail: ${_emailController.text}\nSenha: $_generatedPassword";
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('✅ Dados copiados!'), backgroundColor: Colors.green),
    );
  }

  Future<void> _cadastrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // ✅ LINHA 69 CORRIGIDA - data: EXPLÍCITO!
      final AuthResponse res = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _generatedPassword,
        data: {'full_name': _nomeController.text.trim()}, // ✅ data: AQUI!
      );

      if (res.user != null) {
        await Supabase.instance.client.from('profiles').upsert({
          'user_id': res.user!.id,
          'full_name': _nomeController.text.trim(),
          'telefone': _telefoneController.text.trim(),
          'genero': _selectedGender.toLowerCase(),
          'role': _selectedRole,
          'profile_completed': false,
        }, onConflict: 'user_id');

        await Supabase.instance.client.auth.signOut();
        html.window.localStorage.clear();

        if (mounted) {
          _showSuccessDialog();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erro: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF162a44),
        title: const Text("✅ Sucesso!",
            style: TextStyle(
                color: Color(0xFFd4af37), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Membro cadastrado com sucesso!\n",
                style: TextStyle(color: Colors.white70)),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow("👤 Nome:", _nomeController.text),
                  const SizedBox(height: 4),
                  _buildInfoRow("📧 E-mail:", _emailController.text),
                  const SizedBox(height: 4),
                  _buildInfoRow("🔑 Senha:", _generatedPassword,
                      isPassword: true),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text("⚠️ Copie os dados!",
                style: TextStyle(color: Colors.orange, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _copyToClipboard,
            icon: const Icon(Icons.copy, color: Colors.orange),
            label: const Text("COPIAR DADOS",
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/admin_home',
                (route) => false,
              );
            },
            child: const Text("OK - VOLTAR",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isPassword = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Color(0xFFd4af37), fontSize: 12)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOVO MEMBRO OLYMPUS',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF162a44),
        iconTheme: const IconThemeData(color: Color(0xFFd4af37)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/admin_home',
              (route) => false,
            );
          },
        ),
      ),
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.person_add_alt_1,
                    size: 70, color: Color(0xFFd4af37)),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      _buildField(
                          _nomeController, 'Nome Completo', Icons.person),
                      const SizedBox(height: 15),
                      _buildField(_emailController, 'E-mail', Icons.email),
                      const SizedBox(height: 15),
                      _buildField(_telefoneController, 'Telefone', Icons.phone),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 10),
                        decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Senha Provisória",
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 10)),
                                  Text(_generatedPassword,
                                      style: const TextStyle(
                                          color: Color(0xFFd4af37),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18)),
                                ],
                              ),
                            ),
                            IconButton(
                                icon: const Icon(Icons.copy,
                                    color: Colors.white70),
                                onPressed: _copyToClipboard),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildDropdown('Gênero', _generos, _selectedGender,
                          (val) => setState(() => _selectedGender = val!)),
                      const SizedBox(height: 20),
                      _buildDropdown(
                          'Nível de Acesso',
                          _cargos.keys.toList(),
                          _selectedRole,
                          (val) => setState(() => _selectedRole = val!),
                          labels: _cargos),
                      const SizedBox(height: 35),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _cadastrarUsuario,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFd4af37)),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Color(0xFF162a44))
                              : const Text('CADASTRAR NO SISTEMA',
                                  style: TextStyle(
                                      color: Color(0xFF162a44),
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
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
      validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
    );
  }

  Widget _buildDropdown(String label, List<String> items, String currentVal,
      Function(String?) onChange,
      {Map<String, String>? labels}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: currentVal,
          dropdownColor: const Color(0xFF162a44),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black26,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: items
              .map((i) =>
                  DropdownMenuItem(value: i, child: Text(labels?[i] ?? i)))
              .toList(),
          onChanged: onChange,
        ),
      ],
    );
  }
}
