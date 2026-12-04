
import 'package:flutter/material.dart';

const Color navy = Color(0xFF173B67);
const Color orange = Color(0xFFF28C28);

class RecruiterScreen extends StatefulWidget {
  const RecruiterScreen({super.key});

  @override
  State<RecruiterScreen> createState() => _RecruiterScreenState();
}

class _RecruiterScreenState extends State<RecruiterScreen> {
  final List<Map<String, dynamic>> offers = [];

  final titleController = TextEditingController();
  final companyController = TextEditingController();
  final cityController = TextEditingController();
  final salaryController = TextEditingController();
  final descriptionController = TextEditingController();

  String contractType = 'Temps plein';
  String category = 'Informatique';

  @override
  void dispose() {
    titleController.dispose();
    companyController.dispose();
    cityController.dispose();
    salaryController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void openOfferForm({int? editIndex}) {
    if (editIndex != null) {
      final offer = offers[editIndex];

      titleController.text = offer['title'];
      companyController.text = offer['company'];
      cityController.text = offer['city'];
      salaryController.text = offer['salary'];
      descriptionController.text = offer['description'];

      contractType = offer['type'];
      category = offer['category'];
    } else {
      titleController.clear();
      companyController.clear();
      cityController.clear();
      salaryController.clear();
      descriptionController.clear();

      contractType = 'Temps plein';
      category = 'Informatique';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editIndex == null
                          ? 'Publier une offre'
                          : 'Modifier une offre',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 20),

                    field(titleController, 'Titre du poste'),
                    field(companyController, 'Nom de la société'),
                    field(cityController, 'Ville'),
                    field(salaryController, 'Salaire en DT'),

                    field(
                      descriptionController,
                      'Description du poste',
                      maxLines: 4,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Domaine',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        'Informatique',
                        'Marketing',
                        'Design',
                        'Finance',
                        'Commerce',
                        'Ressources humaines',
                        'Autre',
                      ].map((item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          refreshSheet(() {
                            category = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Type de contrat',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      initialValue: contractType,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        'Temps plein',
                        'Temps partiel',
                        'Stage',
                        'Télétravail',
                        'Hybride',
                      ].map((item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          refreshSheet(() {
                            contractType = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (titleController.text.trim().isEmpty ||
                              companyController.text.trim().isEmpty ||
                              cityController.text.trim().isEmpty ||
                              salaryController.text.trim().isEmpty ||
                              descriptionController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Veuillez remplir tous les champs.',
                                ),
                              ),
                            );
                            return;
                          }

                          final newOffer = {
                            'title': titleController.text.trim(),
                            'company': companyController.text.trim(),
                            'city': cityController.text.trim(),
                            'salary': salaryController.text.trim(),
                            'description':
                                descriptionController.text.trim(),
                            'category': category,
                            'type': contractType,
                          };

                          setState(() {
                            if (editIndex == null) {
                              offers.insert(0, newOffer);
                            } else {
                              offers[editIndex] = newOffer;
                            }
                          });

                          Navigator.pop(sheetContext);

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                editIndex == null
                                    ? 'Offre publiée avec succès.'
                                    : 'Offre modifiée avec succès.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.publish),
                        label: Text(
                          editIndex == null
                              ? 'Publier'
                              : 'Enregistrer les modifications',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void deleteOffer(int index) {
    setState(() {
      offers.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Offre supprimée.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('Espace Recruteur'),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openOfferForm(),
        backgroundColor: orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Publier une offre'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.business_center,
                  color: orange,
                  size: 38,
                ),
                SizedBox(height: 14),
                Text(
                  'Bienvenue dans votre espace professionnel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Publiez vos opportunités et trouvez les meilleurs talents.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Mes offres d’emploi',
                  style: TextStyle(
                    color: navy,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${offers.length} offre(s)',
                style: const TextStyle(
                  color: orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          if (offers.isEmpty)
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 55,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Aucune offre publiée',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Commencez par publier votre première offre.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...offers.asMap().entries.map((entry) {
              final index = entry.key;
              final offer = entry.value;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFFFF0DF),
                            child: Icon(
                              Icons.business,
                              color: orange,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              offer['title'],
                              style: const TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                openOfferForm(editIndex: index);
                              } else if (value == 'delete') {
                                deleteOffer(index);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Modifier'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Supprimer'),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(offer['company']),
                      const SizedBox(height: 7),
                      Text('📍 ${offer['city']}'),
                      Text('💰 ${offer['salary']} DT'),
                      Text('📁 ${offer['category']}'),
                      Text('📄 ${offer['type']}'),

                      const Divider(height: 22),

                      Text(
                        offer['description'],
                        style: const TextStyle(height: 1.4),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
