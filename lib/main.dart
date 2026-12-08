import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'models/job.dart';
import 'widgets/job_card.dart';
import 'models/job_application.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const JobConnectApp());
}

const Color navy = Color(0xFF173B67);
const Color orange = Color(0xFFF28C28);
const Color pageBg = Color(0xFFF5F7FA);

class JobConnectApp extends StatefulWidget {
  const JobConnectApp({super.key});

  @override
  State<JobConnectApp> createState() => _JobConnectAppState();
}

class _JobConnectAppState extends State<JobConnectApp> {
  // Navigator global pour ouvrir les pages depuis les callbacks des onglets.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  int selectedTab = 0;

  final List<Job> jobs = [
    const Job(
      id: 1,
      title: 'Développeur Flutter',
      company: 'Tech Solutions',
      city: 'Tunis',
      domain: 'Informatique',
      type: 'Temps plein',
      salary: '1 800 - 2 500 TND',
      description:
          'Nous recherchons un développeur Flutter motivé pour participer à la création d’applications mobiles modernes. Une bonne connaissance de Dart et Flutter est souhaitée.',
    ),
    const Job(
      id: 2,
      title: 'Développeur Web',
      company: 'Digital Plus',
      city: 'Sousse',
      domain: 'Informatique',
      type: 'Stage',
      salary: '800 - 1 000 TND',
      description:
          'Participez au développement de sites web et découvrez le travail en équipe dans une agence digitale.',
    ),
    const Job(
      id: 3,
      title: 'Assistant Marketing',
      company: 'MarketPro',
      city: 'Sfax',
      domain: 'Marketing',
      type: 'Temps plein',
      salary: '1 200 - 1 600 TND',
      description:
          'Aidez notre équipe à préparer les campagnes marketing, analyser les résultats et gérer les réseaux sociaux.',
    ),
    const Job(
      id: 4,
      title: 'Comptable Junior',
      company: 'Finance Expert',
      city: 'Monastir',
      domain: 'Finance',
      type: 'Temps plein',
      salary: '1 300 - 1 700 TND',
      description:
          'Suivi des opérations comptables, préparation des documents et participation aux clôtures mensuelles.',
    ),
    const Job(
      id: 5,
      title: 'Designer Graphique',
      company: 'Creative Studio',
      city: 'Tunis',
      domain: 'Design',
      type: 'Freelance',
      salary: 'Selon mission',
      description:
          'Création de supports visuels et contenus graphiques pour différents clients.',
    ),
  ];

  final Set<int> favorites = {};
  final List<JobApplication> applications = [];

  void toggleFavorite(Job job) {
    setState(() {
      if (favorites.contains(job.id)) {
        favorites.remove(job.id);
      } else {
        favorites.add(job.id);
      }
    });
  }

  void applyToJob(Job job) {
    debugPrint('BOUTON POSTULER CLIQUÉ');
    final alreadyApplied = applications.any((a) => a.job.id == job.id);
    if (alreadyApplied) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Vous avez déjà postulé à cette offre.')),
      );
      return;
    }
    setState(() => applications.add(JobApplication(job: job)));
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Votre candidature a été enregistrée !')),
    );
  }

  void addJob(Job job) {
    setState(() => jobs.insert(0, job));
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Offre publiée avec succès.')),
    );
  }

  void deleteJob(Job job) {
    setState(() {
      jobs.removeWhere((item) => item.id == job.id);
      favorites.remove(job.id);
      applications.removeWhere((item) => item.job.id == job.id);
    });
  }

  void updateApplicationStatus(JobApplication application, String status) {
    setState(() => application.status = status);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        jobs: jobs,
        favorites: favorites,
        onFavorite: toggleFavorite,
        onOpenJob: openJob,
        onShowJobs: () => setState(() => selectedTab = 1),
      ),
      OffersTab(
        jobs: jobs,
        favorites: favorites,
        onFavorite: toggleFavorite,
        onOpenJob: openJob,
      ),
      FavoritesTab(
        jobs: jobs.where((job) => favorites.contains(job.id)).toList(),
        favorites: favorites,
        onFavorite: toggleFavorite,
        onOpenJob: openJob,
      ),
      CandidateTab(applications: applications),
      RecruiterTab(
        jobs: jobs,
        applications: applications,
        onAdd: addJob,
        onDelete: deleteJob,
        onStatus: updateApplicationStatus,
      ),
      ProfileTab(
        onLoginSuccess: () => setState(() => selectedTab = 0),
      ),
    ];

    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: 'JobConnect TN',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: Scaffold(
        body: IndexedStack(index: selectedTab, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (index) =>
              setState(() => selectedTab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Offres',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favoris',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_search_outlined),
              selectedIcon: Icon(Icons.person_search),
              label: 'Candidat',
            ),
            NavigationDestination(
              icon: Icon(Icons.business_center_outlined),
              selectedIcon: Icon(Icons.business_center),
              label: 'Recruteur',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_circle_outlined),
              selectedIcon: Icon(Icons.account_circle),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  void openJob(Job job) {
    debugPrint('OPEN JOB: ${job.title}');
    // Utiliser le Navigator de MaterialApp (le context de cet état est au-dessus).
    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => JobDetailsPage(
          job: job,
          isFavorite: favorites.contains(job.id),
          onFavorite: () => toggleFavorite(job),
          onApply: () => applyToJob(job),
        ),
      ),
    );
  }
}


class HomeTab extends StatelessWidget {
  final List<Job> jobs;
  final Set<int> favorites;
  final Function(Job) onFavorite;
  final Function(Job) onOpenJob;
  final VoidCallback onShowJobs;

  const HomeTab({
    super.key,
    required this.jobs,
    required this.favorites,
    required this.onFavorite,
    required this.onOpenJob,
    required this.onShowJobs,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'JobConnect TN',
            style: TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Image de présentation
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/job_banner.png',
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Trouvez le travail\nde vos rêves.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Les opportunités professionnelles en Tunisie, au même endroit.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: onShowJobs,
                  icon: const Icon(Icons.search),
                  label: const Text('Explorer les offres'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _StatCard(number: '${jobs.length}', label: 'Offres'),
              const SizedBox(width: 10),
              const _StatCard(number: '5', label: 'Domaines'),
              const SizedBox(width: 10),
              const _StatCard(number: '24/7', label: 'Accès'),
            ],
          ),
          const SizedBox(height: 24),
          const SectionTitle(title: 'Offres récentes'),
          const SizedBox(height: 10),
          ...jobs.take(3).map(
            (job) => JobCard(
              job: job,
              isFavorite: favorites.contains(job.id),
              onFavorite: () => onFavorite(job),
              onTap: () => onOpenJob(job),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onShowJobs,
            child: const Text('Voir toutes les offres'),
          ),
        ],
      ),
    );
  }
}

class OffersTab extends StatefulWidget {
  final List<Job> jobs;
  final Set<int> favorites;
  final Function(Job) onFavorite;
  final Function(Job) onOpenJob;

  const OffersTab({
    super.key,
    required this.jobs,
    required this.favorites,
    required this.onFavorite,
    required this.onOpenJob,
  });

  @override
  State<OffersTab> createState() => _OffersTabState();
}

class _OffersTabState extends State<OffersTab> {
  String search = '';
  String selectedDomain = 'Tous';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.jobs.where((job) {
      final matchesSearch =
          '${job.title} ${job.company} ${job.city}'.toLowerCase().contains(
                search.toLowerCase(),
              );
      final matchesDomain =
          selectedDomain == 'Tous' || job.domain == selectedDomain;
      return matchesSearch && matchesDomain;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'Offres d’emploi'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Poste, entreprise ou ville...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                'Tous',
                'Informatique',
                'Marketing',
                'Finance',
                'Design',
              ].map((domain) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(domain),
                    selected: selectedDomain == domain,
                    onSelected: (_) =>
                        setState(() => selectedDomain = domain),
                    selectedColor: orange.withValues(alpha: 0.2),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    message: 'Aucune offre trouvée.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final job = filtered[index];
                      return JobCard(
                        job: job,
                        isFavorite: widget.favorites.contains(job.id),
                        onFavorite: () => widget.onFavorite(job),
                        onTap: () => widget.onOpenJob(job),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class FavoritesTab extends StatelessWidget {
  final List<Job> jobs;
  final Set<int> favorites;
  final Function(Job) onFavorite;
  final Function(Job) onOpenJob;

  const FavoritesTab({
    super.key,
    required this.jobs,
    required this.favorites,
    required this.onFavorite,
    required this.onOpenJob,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'Mes favoris'),
          Expanded(
            child: jobs.isEmpty
                ? const EmptyState(
                    icon: Icons.favorite_border,
                    message: 'Vous n’avez pas encore ajouté de favoris.',
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: jobs
                        .map(
                          (job) => JobCard(
                            job: job,
                            isFavorite: favorites.contains(job.id),
                            onFavorite: () => onFavorite(job),
                            onTap: () => onOpenJob(job),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class CandidateTab extends StatelessWidget {
  final List<JobApplication> applications;

  const CandidateTab({super.key, required this.applications});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'Espace candidat'),
          Expanded(
            child: applications.isEmpty
                ? const EmptyState(
                    icon: Icons.assignment_outlined,
                    message:
                        'Vos candidatures apparaîtront ici après avoir postulé à une offre.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: applications.length,
                    itemBuilder: (context, index) {
                      final application = applications[index];
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFE8D2),
                            child: Icon(Icons.work, color: orange),
                          ),
                          title: Text(
                            application.job.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${application.job.company} • ${application.job.city}\nStatut : ${application.status}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class RecruiterTab extends StatelessWidget {
  final List<Job> jobs;
  final List<JobApplication> applications;
  final Function(Job) onAdd;
  final Function(Job) onDelete;
  final Function(JobApplication, String) onStatus;

  const RecruiterTab({
    super.key,
    required this.jobs,
    required this.applications,
    required this.onAdd,
    required this.onDelete,
    required this.onStatus,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeader(title: 'Espace recruteur'),
          const SizedBox(height: 12),
          const Text(
            'Gérez vos offres et consultez les candidatures reçues.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AddJobDialog(onAdd: onAdd),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Publier une offre'),
          ),
          const SizedBox(height: 22),
          const SectionTitle(title: 'Offres publiées'),
          if (jobs.isEmpty)
            const Text('Aucune offre publiée.')
          else
            ...jobs.map(
              (job) => Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(job.title),
                  subtitle: Text('${job.company} • ${job.city}'),
                  trailing: IconButton(
                    tooltip: 'Supprimer',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => onDelete(job),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 22),
          const SectionTitle(title: 'Candidatures reçues'),
          if (applications.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text('Aucune candidature pour le moment.'),
            )
          else
            ...applications.map(
              (application) => Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.job.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: application.status,
                        decoration: const InputDecoration(
                          labelText: 'Statut de candidature',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'En attente',
                            child: Text('En attente'),
                          ),
                          DropdownMenuItem(
                            value: 'Acceptée',
                            child: Text('Acceptée'),
                          ),
                          DropdownMenuItem(
                            value: 'Refusée',
                            child: Text('Refusée'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) onStatus(application, value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AddJobDialog extends StatefulWidget {
  final Function(Job) onAdd;

  const AddJobDialog({super.key, required this.onAdd});

  @override
  State<AddJobDialog> createState() => _AddJobDialogState();
}

class _AddJobDialogState extends State<AddJobDialog> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final companyController = TextEditingController();
  final cityController = TextEditingController();
  final salaryController = TextEditingController();
  final descriptionController = TextEditingController();
  String domain = 'Informatique';
  String type = 'Temps plein';

  @override
  void dispose() {
    titleController.dispose();
    companyController.dispose();
    cityController.dispose();
    salaryController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouvelle offre'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(titleController, 'Intitulé du poste'),
                _field(companyController, 'Entreprise'),
                _field(cityController, 'Ville'),
                _field(salaryController, 'Salaire'),
                DropdownButtonFormField<String>(
                  initialValue: domain,
                  decoration: const InputDecoration(labelText: 'Domaine'),
                  items: const [
                    'Informatique',
                    'Marketing',
                    'Finance',
                    'Design',
                    'Autre',
                  ]
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => domain = v ?? domain),
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type de contrat'),
                  items: const [
                    'Temps plein',
                    'Temps partiel',
                    'Stage',
                    'Freelance',
                  ]
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                _field(
                  descriptionController,
                  'Description du poste',
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            widget.onAdd(
              Job(
                id: DateTime.now().microsecondsSinceEpoch,
                title: titleController.text.trim(),
                company: companyController.text.trim(),
                city: cityController.text.trim(),
                domain: domain,
                type: type,
                salary: salaryController.text.trim().isEmpty
                    ? 'Non précisé'
                    : salaryController.text.trim(),
                description: descriptionController.text.trim().isEmpty
                    ? 'Aucune description fournie.'
                    : descriptionController.text.trim(),
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('Publier'),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Champ obligatoire' : null,
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  final VoidCallback onLoginSuccess;

  const ProfileTab({super.key, required this.onLoginSuccess});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PageHeader(title: 'Mon profil'),
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFFFE8D2),
            child: Icon(Icons.person, size: 48, color: navy),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Bienvenue sur JobConnect TN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Votre plateforme d’emploi en Tunisie',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.login, color: navy),
                  title: const Text('Se connecter'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SimpleAuthPage(
                      onLoginSuccess: onLoginSuccess,
                    ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: navy),
                  title: Text('À propos'),
                  subtitle: Text('JobConnect TN — Démo académique'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Cette version est une démonstration locale : les données ne sont pas encore reliées à un serveur.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class SimpleAuthPage extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const SimpleAuthPage({super.key, required this.onLoginSuccess});

  @override
  State<SimpleAuthPage> createState() => _SimpleAuthPageState();
}

class _SimpleAuthPageState extends State<SimpleAuthPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isCandidate = true;
  bool accepted = false;
  bool isRegistering = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Veuillez saisir votre adresse e-mail.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Veuillez saisir une adresse e-mail valide.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMessage('Un e-mail de réinitialisation a été envoyé.');
    } on FirebaseAuthException catch (e) {
      _showMessage('Erreur : ${e.message ?? e.code}');
    } catch (e) {
      _showMessage('Erreur inattendue : $e');
    }
  }

  Future<void> _submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Veuillez remplir tous les champs.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Veuillez saisir une adresse e-mail valide.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Le mot de passe doit contenir au moins 6 caractères.');
      return;
    }

    if (isRegistering && !accepted) {
      _showMessage('Veuillez accepter les conditions d’utilisation.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final auth = FirebaseAuth.instance;
      final selectedRole = isCandidate ? 'Candidat' : 'Recruteur';

      if (isRegistering) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw Exception('Utilisateur Firebase introuvable après inscription.');
        }

        // Save the selected role in Firebase Authentication.
        await user.updateDisplayName(selectedRole);

        // Create the user's Firestore document using the Firebase UID.
        // The current form does not ask for a full name, so use the email
        // prefix as a temporary display name until profile editing is added.
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': email.split('@').first,
          'email': email,
          'role': selectedRole,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        final credential = await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final user = credential.user;
        final savedRole = user?.displayName;
        if (savedRole != null && savedRole.isNotEmpty && savedRole != selectedRole) {
          await auth.signOut();
          _showMessage('Ce compte est enregistré comme $savedRole.');
          return;
        }

        // Ensure accounts created before Firestore integration also get a profile.
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': email.split('@').first,
            'email': email,
            'role': savedRole ?? selectedRole,
            'lastLoginAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }

      if (!mounted) return;
      _showMessage(
        isRegistering
            ? 'Compte créé avec succès ! Bienvenue sur JobConnect TN.'
            : 'Connexion réussie ! Bienvenue sur JobConnect TN.',
      );
      widget.onLoginSuccess();
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      var message = 'Une erreur d’authentification est survenue.';
      switch (e.code) {
        case 'email-already-in-use':
          message = 'Cette adresse e-mail est déjà utilisée.';
          break;
        case 'invalid-email':
          message = 'Adresse e-mail invalide.';
          break;
        case 'weak-password':
          message = 'Mot de passe trop faible.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'E-mail ou mot de passe incorrect.';
          break;
        case 'too-many-requests':
          message = 'Trop de tentatives. Réessayez plus tard.';
          break;
        case 'network-request-failed':
          message = 'Vérifiez votre connexion Internet.';
          break;
        case 'operation-not-allowed':
          message = 'Le fournisseur Email/Password n’est pas activé dans Firebase.';
          break;
      }
      _showMessage(message);
    } catch (e) {
      _showMessage('Erreur inattendue : $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isRegistering ? 'Créer un compte' : 'Connexion'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.work, color: orange, size: 60),
          const SizedBox(height: 12),
          const Text(
            'Bienvenue !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Adresse e-mail',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Mot de passe',
              prefixIcon: Icon(Icons.lock_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Je suis :', style: TextStyle(fontWeight: FontWeight.bold)),
          RadioGroup<bool>(
            groupValue: isCandidate,
            onChanged: (bool? value) {
  if (value != null) {
    setState(() {
      isCandidate = value;
    });
  }
},
            child: const Column(
              children: [
                RadioListTile<bool>(
                  value: true,
                  title: Text('Candidat'),
                ),
                RadioListTile<bool>(
                  value: false,
                  title: Text('Recruteur'),
                ),
              ],
            ),
          ),
          if (isRegistering)
            CheckboxListTile(
              value: accepted,
              contentPadding: EdgeInsets.zero,
              title: const Text('J’accepte les conditions d’utilisation'),
              onChanged: isLoading
                  ? null
                  : (v) => setState(() => accepted = v ?? false),
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: isLoading ? null : _submit,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isRegistering ? 'Créer un compte' : 'Se connecter'),
          ),
          if (!isRegistering)
            TextButton(
              onPressed: isLoading ? null : _resetPassword,
              child: const Text('Mot de passe oublié ?'),
            ),
          TextButton(
            onPressed: isLoading
                ? null
                : () => setState(() {
                      isRegistering = !isRegistering;
                      accepted = false;
                    }),
            child: Text(
              isRegistering
                  ? 'Déjà un compte ? Se connecter'
                  : 'Créer un compte',
            ),
          ),
        ],
      ),
    );
  }
}

class JobDetailsPage extends StatelessWidget {
  final Job job;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onApply;

  const JobDetailsPage({
    super.key,
    required this.job,
    required this.isFavorite,
    required this.onFavorite,
    required this.onApply,
  });

  // Ouvrir le site de l'entreprise via Google
  Future<void> _openCompanyWebsite(BuildContext context) async {
    final Uri url = Uri.https(
      'www.google.com',
      '/search',
      {'q': '${job.company} site officiel'},
    );

    final bool opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ouvrir le lien.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l’offre'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  job.company,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _DetailLine(
            icon: Icons.location_on_outlined,
            text: job.city,
          ),
          _DetailLine(
            icon: Icons.category_outlined,
            text: job.domain,
          ),
          _DetailLine(
            icon: Icons.schedule,
            text: job.type,
          ),
          _DetailLine(
            icon: Icons.payments_outlined,
            text: job.salary,
          ),

          const SizedBox(height: 22),

          const SectionTitle(
            title: 'Description du poste',
          ),

          const SizedBox(height: 8),

          Text(
            job.description,
            style: const TextStyle(height: 1.5),
          ),

          const SizedBox(height: 24),

          // Bouton favoris
          OutlinedButton.icon(
            onPressed: onFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: orange,
            ),
            label: Text(
              isFavorite
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
            ),
          ),

          const SizedBox(height: 10),

          // Bouton postuler
          ElevatedButton.icon(
            onPressed: onApply,
            icon: const Icon(Icons.send),
            label: const Text('Postuler maintenant'),
          ),

          const SizedBox(height: 10),

          // Bouton site de l'entreprise
          OutlinedButton.icon(
            onPressed: () => _openCompanyWebsite(context),
            icon: const Icon(Icons.language),
            label: const Text(
              'Visiter le site de l’entreprise',
            ),
          ),
        ],
      ),
    );
  }
}

 
class PageHeader extends StatelessWidget {
  final String title;

  const PageHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: navy,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number;
  final String label;

  const _StatCard({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: const TextStyle(
                color: orange,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: orange),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 54, color: Colors.black26),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
