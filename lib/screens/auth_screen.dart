
import 'package:flutter/material.dart';

const Color authNavy = Color(0xFF173B67);
const Color authOrange = Color(0xFFF28C28);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool obscurePassword = true;
  String accountType = 'Candidat';

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void submit() {
    if (!isLogin && nameController.text.trim().isEmpty) {
      message('Veuillez saisir votre nom.');
      return;
    }

    if (emailController.text.trim().isEmpty ||
        !emailController.text.contains('@')) {
      message('Veuillez saisir un email valide.');
      return;
    }

    if (passwordController.text.length < 6) {
      message('Le mot de passe doit contenir au moins 6 caractères.');
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      '/home',
      arguments: accountType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: authNavy,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Icon(
                    Icons.work,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'JobConnect TN',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: authNavy,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Votre avenir professionnel commence ici.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(23),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isLogin ? 'Bienvenue !' : 'Créer un compte',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: authNavy,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        isLogin
                            ? 'Connectez-vous à votre espace professionnel.'
                            : 'Rejoignez la communauté JobConnect TN.',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 23),

                      if (!isLogin) ...[
                        const Text(
                          'Nom complet',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: nameController,
                          decoration: fieldDecoration(
                            'Votre nom',
                            Icons.person_outline,
                          ),
                        ),
                        const SizedBox(height: 17),
                      ],

                      const Text(
                        'Adresse email',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: fieldDecoration(
                          'exemple@email.com',
                          Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: 17),

                      const Text(
                        'Mot de passe',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: fieldDecoration(
                          'Minimum 6 caractères',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        'Type de compte',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          accountChoice(
                            'Candidat',
                            Icons.person_outline,
                          ),
                          const SizedBox(width: 10),
                          accountChoice(
                            'Recruteur',
                            Icons.business_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: authNavy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: Text(
                            isLogin
                                ? 'Se connecter'
                                : 'Créer mon compte',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 17),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              isLogin = !isLogin;
                            });
                          },
                          child: Text(
                            isLogin
                                ? 'Pas encore de compte ? Inscrivez-vous'
                                : 'Vous avez déjà un compte ? Connectez-vous',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: authNavy,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'JobConnect TN • Trouvez votre prochaine opportunité',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black45,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration fieldDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: authNavy),
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }

  Widget accountChoice(String type, IconData icon) {
    final selected = accountType == type;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            accountType = type;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFEAF1FA)
                : const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? authNavy
                  : Colors.grey.shade300,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: authNavy),
              const SizedBox(height: 5),
              Text(
                type,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? authNavy
                      : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


