import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AtletaPerfilScreen extends StatefulWidget {
  const AtletaPerfilScreen({super.key});

  @override
  State<AtletaPerfilScreen> createState() => _AtletaPerfilScreenState();
}

class _AtletaPerfilScreenState extends State<AtletaPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cepController = TextEditingController();
  final _ruaController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _estadoController = TextEditingController();
  final _numeroController = TextEditingController();
  final _complementoController = TextEditingController();

  XFile? _imageFile;
  Uint8List? _webImage;
  bool _isLoading = false;

  Future<void> _buscarCEP(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanCep.length != 8) return;

    setState(() => _isLoading = true);
    try {
      final response =
          await http.get(Uri.parse('https://viacep.com.br/ws/$cleanCep/json/'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['erro'] == null) {
          setState(() {
            _ruaController.text = data['logradouro'] ?? '';
            _bairroController.text = data['bairro'] ?? '';
            _cidadeController.text = data['localidade'] ?? '';
            _estadoController.text = data['uf'] ?? '';
          });
        }
      }
    } catch (e) {
      debugPrint("Erro CEP: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageFile = pickedFile;
        _webImage = bytes;
      });
    }
  }

  Future<void> _salvarPerfil() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      String? imageUrl;

      if (_webImage != null) {
        final fileName = 'avatar_${user.id}.jpg';

        // CORREÇÃO: uploadBinary é o que aceita Uint8List (bytes) no Web
        await Supabase.instance.client.storage.from('avatars').uploadBinary(
              fileName,
              _webImage!,
              fileOptions:
                  const FileOptions(upsert: true, contentType: 'image/jpeg'),
            );

        imageUrl = Supabase.instance.client.storage
            .from('avatars')
            .getPublicUrl(fileName);
      }

      await Supabase.instance.client.from('profiles').upsert({
        'user_id': user.id,
        'cep': _cepController.text,
        'address': _ruaController.text,
        'neighborhood': _bairroController.text,
        'city': _cidadeController.text,
        'state': _estadoController.text,
        'number': _numeroController.text,
        'complement': _complementoController.text,
        'avatar_url': imageUrl,
        'profile_completed': true,
      });

      if (!mounted) return; // CORREÇÃO: Evita erro de BuildContext

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perfil Concluído!")),
      );

      await Supabase.instance.client.auth.signOut();

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF162a44),
      appBar: AppBar(
        title: const Text("CONCLUIR CADASTRO",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white24,
                  backgroundImage:
                      _webImage != null ? MemoryImage(_webImage!) : null,
                  child: _webImage == null
                      ? const Icon(Icons.camera_alt,
                          color: Color(0xFFd4af37), size: 30)
                      : null,
                ),
              ),
              const SizedBox(height: 30),
              _buildField(_cepController, "CEP", Icons.location_on,
                  onChanged: _buscarCEP),
              _buildField(_ruaController, "Rua", Icons.home),
              Row(
                children: [
                  Expanded(
                      child:
                          _buildField(_numeroController, "Nº", Icons.numbers)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildField(
                          _complementoController, "Comp.", Icons.add,
                          required: false)),
                ],
              ),
              _buildField(_bairroController, "Bairro", Icons.map),
              _buildField(_cidadeController, "Cidade", Icons.location_city),
              _buildField(_estadoController, "Estado", Icons.flag),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFd4af37)),
                  onPressed: _isLoading ? null : _salvarPerfil,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Color(0xFF162a44))
                      : const Text("FINALIZAR",
                          style: TextStyle(
                              color: Color(0xFF162a44),
                              fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
      TextEditingController controller, String label, IconData icon,
      {bool required = true, Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: const Color(0xFFd4af37)),
          filled: true,
          fillColor: Colors.white10,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (v) =>
            (required && (v == null || v.isEmpty)) ? "Obrigatório" : null,
      ),
    );
  }
}
