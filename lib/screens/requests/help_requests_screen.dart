import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/help_request_model.dart';
import '../../services/help_request_service.dart';
import 'location_picker_screen.dart';

const Color requestCaramel = Color(0xFF087F5B);
const Color requestBrown = Color(0xFF064E3B);
const Color requestCream = Color(0xFFFFFAF3);
const Color requestSand = Color(0xFF087F5B);
const Color requestLight = Color(0xFFF5E9D7);

class HelpRequestsScreen extends StatefulWidget {
  const HelpRequestsScreen({super.key});

  @override
  State<HelpRequestsScreen> createState() =>
      _HelpRequestsScreenState();
}

class _HelpRequestsScreenState extends State<HelpRequestsScreen> {
  final HelpRequestService _service = HelpRequestService();

  Future<void> _createRequest() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _CreateRequestDialog(),
    );

    if (result == null) return;

    try {
      await _service.createRequest(
        category: result['category']!,
        description: result['description']!,
        address: result['address']!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Өтінішіңіз сәтті жіберілді!'),
          backgroundColor: requestCaramel,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Өтініш жіберілмеді: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _acceptRequest(String id) async {
    try {
      await _service.acceptRequest(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Өтініш қабылданды!'),
          backgroundColor: requestCaramel,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _completeRequest(String id) async {
    try {
      await _service.completeRequest(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Өтініш орындалды деп белгіленді.'),
          backgroundColor: requestCaramel,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Алдымен жүйеге кіріңіз.')),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: requestCream,
            body: Center(
              child: CircularProgressIndicator(
                color: requestCaramel,
              ),
            ),
          );
        }

        if (snapshot.hasError ||
            !snapshot.hasData ||
            !snapshot.data!.exists) {
          return Scaffold(
            backgroundColor: requestCream,
            appBar: AppBar(
              title: const Text('Көмек өтініштері'),
              backgroundColor: requestCream,
            ),
            body: const Center(
              child: Text('Профильді жүктеу мүмкін болмады.'),
            ),
          );
        }

        final data = snapshot.data!.data()!;
        final role = data['role']?.toString() ?? '';

        if (role == 'elderly') {
          return _elderlyPage();
        }

        if (role == 'caregiver') {
          return _caregiverPage();
        }

        return const Scaffold(
          body: Center(
            child: Text('Пайдаланушы рөлі анықталмады.'),
          ),
        );
      },
    );
  }

  Widget _elderlyPage() {
    return Scaffold(
      backgroundColor: requestCream,
      appBar: AppBar(
        title: const Text(
          'Менің өтініштерім',
          style: TextStyle(
            color: requestBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: requestCream,
        elevation: 0,
        iconTheme: const IconThemeData(color: requestBrown),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRequest,
        backgroundColor: requestCaramel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Көмек сұрау'),
      ),
      body: _requestList(
        stream: _service.myRequestsStream(),
        mode: 'owner',
      ),
    );
  }

  Widget _caregiverPage() {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: requestCream,
        appBar: AppBar(
          title: const Text(
            'Көмек өтініштері',
            style: TextStyle(
              color: requestBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: requestCream,
          elevation: 0,
          iconTheme: const IconThemeData(color: requestBrown),
          bottom: const TabBar(
            labelColor: requestCaramel,
            unselectedLabelColor: Colors.black54,
            indicatorColor: requestCaramel,
            tabs: [
              Tab(text: 'Жаңа өтініштер'),
              Tab(text: 'Мен қабылдаған'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _requestList(
              stream: _service.availableRequestsStream(),
              mode: 'available',
            ),
            _requestList(
              stream: _service.acceptedRequestsStream(),
              mode: 'accepted',
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestList({
    required Stream<List<HelpRequestModel>> stream,
    required String mode,
  }) {
    return StreamBuilder<List<HelpRequestModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: requestCaramel,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Деректерді жүктеу қатесі:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final requests = snapshot.data ?? [];

        if (requests.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.inbox_outlined,
                    size: 75,
                    color: requestSand,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    mode == 'owner'
                        ? 'Сізде әзірге өтініш жоқ.'
                        : mode == 'available'
                        ? 'Жаңа өтініштер әзірге жоқ.'
                        : 'Сіз әлі өтініш қабылдамадыңыз.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: requestBrown,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 95),
            itemCount: requests.length,
            separatorBuilder: (_, _) =>
            const SizedBox(height: 14),
        itemBuilder: (context, index) {
        final request = requests[index];
        return _requestCard(request, mode);
        },
        );
      },
    );
  }

  Widget _requestCard(
      HelpRequestModel request,
      String mode,
      ) {
    final statusText = switch (request.status) {
      'pending' => 'Көмекші күтілуде',
      'accepted' => 'Қабылданды',
      'completed' => 'Орындалды',
      _ => 'Белгісіз мәртебе',
    };

    final statusColor = switch (request.status) {
      'pending' => Colors.orange.shade700,
      'accepted' => requestCaramel,
      'completed' => Colors.green.shade700,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: requestLight),
        boxShadow: [
          BoxShadow(
            color: requestBrown.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.category,
                  style: const TextStyle(
                    color: requestBrown,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            request.description,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
          if (request.address.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: requestCaramel,
                  size: 19,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    request.address,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (mode != 'owner') ...[
            const SizedBox(height: 10),
            Text(
              'Өтініш иесі: ${request.ownerName}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
          if (mode == 'owner' &&
              request.acceptedByName.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Қабылдаған көмекші: ${request.acceptedByName}',
              style: const TextStyle(
                color: requestCaramel,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (request.createdAt != null) ...[
            const SizedBox(height: 10),
            Text(
              'Күні: ${_formatDate(request.createdAt!)}',
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 12,
              ),
            ),
          ],
          if (mode == 'available' &&
              request.status == 'pending') ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 47,
              child: ElevatedButton(
                onPressed: () => _acceptRequest(request.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: requestCaramel,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('Өтінішті қабылдау'),
              ),
            ),
          ],
          if (mode == 'accepted' &&
              request.status == 'accepted') ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 47,
              child: ElevatedButton(
                onPressed: () => _completeRequest(request.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: requestBrown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('Орындалды деп белгілеу'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day.$month.${local.year}  $hour:$minute';
  }
}

// Көмек түрлерінің деректері
class _HelpCategory {
  final String name;
  final String image;
  final IconData icon;

  const _HelpCategory({
    required this.name,
    required this.image,
    required this.icon,
  });
}

// Өтініш жасау терезесі
class _CreateRequestDialog extends StatefulWidget {
  const _CreateRequestDialog();

  @override
  State<_CreateRequestDialog> createState() =>
      _CreateRequestDialogState();
}

class _CreateRequestDialogState
    extends State<_CreateRequestDialog> {
  final _formKey = GlobalKey<FormState>();

  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();

  String _category = 'Азық-түлік сатып алу';

  final List<_HelpCategory> _categories = const [
    _HelpCategory(
      name: 'Азық-түлік сатып алу',
      image:
      'https://images.unsplash.com/photo-1542838132-92c53300491e?w=600',
      icon: Icons.shopping_basket_outlined,
    ),
    _HelpCategory(
      name: 'Дәріханаға бару',
      image:
      'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=600',
      icon: Icons.medication_outlined,
    ),
    _HelpCategory(
      name: 'Үй шаруасына көмек',
      image:
      'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=600',
      icon: Icons.cleaning_services_outlined,
    ),
    _HelpCategory(
      name: 'Серуендеуге көмек',
      image:
      'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=600',
      icon: Icons.directions_walk,
    ),
    _HelpCategory(
      name: 'Дәрігерге баруға көмек',
      image:
      'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=600',
      icon: Icons.local_hospital_outlined,
    ),
    _HelpCategory(
      name: 'Басқа',
      image:
      'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=600',
      icon: Icons.more_horiz,
    ),
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _chooseAddress() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialAddress: _addressController.text.trim(),
        ),
      ),
    );

    if (!mounted || result == null) return;

    final address = result['address']?.toString() ?? '';

    if (address.isNotEmpty) {
      setState(() {
        _addressController.text = address;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      {
        'category': _category,
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
      },
    );
  }

  Widget _categoryCard(_HelpCategory category) {
    final selected = _category == category.name;

    return GestureDetector(
      onTap: () {
        setState(() {
          _category = category.name;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? requestLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? requestCaramel : Colors.black12,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    category.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                  return Container(
                  color: requestLight,
                  child: Icon(
                  category.icon,
                  size: 42,
                  color: requestCaramel,
                  ),
                  );
                  },
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;

                      return Container(
                        color: requestLight,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: requestCaramel,
                          ),
                        ),
                      );
                    },
                  ),
                  if (selected)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: requestCaramel,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 9,
              ),
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? requestBrown : Colors.black87,
                  fontSize: 12,
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: requestCream,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      title: const Text(
        'Көмек сұрау',
        style: TextStyle(
          color: requestBrown,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Қандай көмек қажет?',
                  style: TextStyle(
                    color: requestBrown,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),

                // Суреттері бар көмек түрлері
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _categories.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    return _categoryCard(_categories[index]);
                  },
                ),

                const SizedBox(height: 18),

                // Басқа таңдалған кезде түсіндірме
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: _category == 'Басқа'
                        ? 'Қандай көмек қажет екенін жазыңыз'
                        : 'Қосымша ақпарат',
                    hintText: _category == 'Басқа'
                        ? 'Қажетті көмекті толық сипаттаңыз...'
                        : 'Өтінішіңіз туралы қосымша мәлімет...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (value) {
                    if (_category == 'Басқа' &&
                        (value == null || value.trim().length < 5)) {
                      return 'Көмек түрін кемінде 5 таңбамен сипаттаңыз.';
                    }

                    if (value != null && value.trim().length > 1000) {
                      return 'Мәтін 1000 таңбадан аспауы керек.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Мекенжайды картадан таңдау
                const Text(
                  'Мекенжай',
                  style: TextStyle(
                    color: requestBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 9),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: requestLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_addressController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: requestCaramel,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _addressController.text,
                                  style: const TextStyle(
                                    color: requestBrown,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: _chooseAddress,
                        icon: const Icon(
                          Icons.map_outlined,
                          color: requestCaramel,
                        ),
                        label: Text(
                          _addressController.text.isEmpty
                              ? 'Картадан мекенжай таңдау'
                              : 'Мекенжайды өзгерту',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: requestBrown,
                          side: const BorderSide(
                            color: requestCaramel,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                TextFormField(
                  controller: _addressController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Немесе мекенжайды қолмен енгізіңіз',
                    prefixIcon: const Icon(
                      Icons.edit_location_alt_outlined,
                      color: requestCaramel,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Мекенжайды картадан таңдаңыз немесе енгізіңіз.';
                    }

                    if (value.trim().length > 300) {
                      return 'Мекенжай тым ұзын.';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Бас тарту',
            style: TextStyle(color: Colors.black54),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: requestCaramel,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Жіберу'),
        ),
      ],
    );
  }
}