import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/admin_home.dart';
import 'screens/atleta_cadastro_screen.dart';
import 'screens/atleta_perfil_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://myiopnxdazceiayfmosr.supabase.co',
    anonKey: 'sb_publishable_wCqfXv8Uw_t3e4sA69zgqQ_Rg419IGH',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Olympus Voleibol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF162a44)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/admin_home': (context) => const AdminHomeScreen(),
        '/atleta_cadastro': (context) => const AtletaCadastroScreen(),
        '/atleta_perfil': (context) => const AtletaPerfilScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

        if (session == null) {
          return const LoginScreen();
        }

        return FutureBuilder<Map<String, dynamic>?>(
          future: _checkUserProfile(session.user.id),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = profileSnapshot.data;

            if (profile == null) {
              return const AtletaPerfilScreen();
            }

            final String role = profile['role'] ?? 'atleta';
            final bool completed = profile['profile_completed'] ?? false;

            if (role == 'admin') {
              return const AdminHomeScreen();
            } else if (!completed) {
              return const AtletaPerfilScreen();
            } else {
              return _buildAtletaHome(role);
            }
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>?> _checkUserProfile(String userId) async {
    try {
      return await Supabase.instance.client
          .from('profiles')
          .select('role, profile_completed')
          .eq('user_id', userId)
          .maybeSingle();
    } catch (e) {
      print('Erro ao buscar perfil: $e');
      return null;
    }
  }

  Widget _buildAtletaHome(String role) {
    String title = 'Home Atleta';
    if (role == 'treinador')
      title = 'Painel do Treinador';
    else if (role == 'socio') title = 'Área do Sócio';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF162a44),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Bem-vindo!', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 20),
            Text('Perfil: $role', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
