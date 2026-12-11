import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../plan/plan_screen.dart';
import '../profile/profile_screen.dart';
import '../../services/auth_service.dart';
import '../requests/help_requests_screen.dart';
import '../ai/ai_assistant_screen.dart';

const Color caramel = Color(0xFF087F5B);
const Color darkBrown = Color(0xFF064E3B);
const Color cream = Color(0xFFF7FAF7);
const Color lightCream = Color(0xFFE2F1E9);
const Color sand = Color(0xFF9BBEAA);
const Color softBrown = Color(0xFF527568);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final User? user = FirebaseAuth.instance.currentUser;

  void _openRequests() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HelpRequestsScreen(),
      ),
    );
  }

  void _openAiAssistant(String role) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AiAssistantScreen(role: role),
      ),
    );
  }

  void _openPlan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PlanScreen(),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    await AuthService().logout();
  }

  void _showComingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title бөлімі әзірленуде'),
        backgroundColor: darkBrown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _todayDate() {
    const months = [
      'қаңтар',
      'ақпан',
      'наурыз',
      'сәуір',
      'мамыр',
      'маусым',
      'шілде',
      'тамыз',
      'қыркүйек',
      'қазан',
      'қараша',
      'желтоқсан',
    ];

    final now = DateTime.now();

    return '${now.day} ${months[now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: cream,
            body: Center(
              child: CircularProgressIndicator(
                color: caramel,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: cream,
            body: Center(
              child: Text('Деректерді жүктеу кезінде қате орын алды'),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: cream,
            body: Center(
              child: Text('Пайдаланушы деректері табылмады'),
            ),
          );
        }

        final data = snapshot.data!.data() ?? {};

        final role = data['role']?.toString() ?? 'elderly';

        final name = data['name']?.toString() ??
            data['fullName']?.toString() ??
            'Қолданушы';

        final isCaregiver = role == 'caregiver';

        return Scaffold(
          backgroundColor: cream,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeader(),
                ),
                SliverToBoxAdapter(
                  child: isCaregiver
                      ? _buildCaregiverContent(name)
                      : _buildElderlyContent(name),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNavigation(role),
        );
      },
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 17, 22, 24),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: lightCream,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: caramel,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qamqorlyq',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                Text(
                  'Қамқорлық әр күннен басталады',
                  style: TextStyle(
                    color: softBrown,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          _roundButton(
            Icons.notifications_none_rounded,
                () => _showComingSoon('Хабарландырулар'),
          ),
          const SizedBox(width: 9),
          _roundButton(
            Icons.logout_rounded,
            _logout,
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(
            icon,
            color: darkBrown,
            size: 21,
          ),
        ),
      ),
    );
  }

  // ELDERLY DASHBOARD

  Widget _buildElderlyContent(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Сәлем, $name!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: darkBrown,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    color: caramel,
                    size: 14,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    _todayDate(),
                    style: const TextStyle(
                      color: softBrown,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              const Text(
                'Бүгінгі күніңіз қуаныш пен жақсылыққа толы болсын!',
                style: TextStyle(
                  color: softBrown,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _buildElderlyHero(),
        const SizedBox(height: 30),
        _sectionTitle(
          'Бүгінгі жоспарыңыз',
          'Күнделікті істеріңіз бір жерде',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: _buildPlanCard(),
        ),
        const SizedBox(height: 30),
        _sectionTitle(
          'Қамқорлық әлемі',
          'Сізге арналған пайдалы кеңестер',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: _buildTipsSection(),
        ),
        const SizedBox(height: 30),
        _buildAiBanner('elderly'),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: _buildQuickHelpCard(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ELDERLY PHOTO BANNER

  Widget _buildElderlyHero() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        height: 270,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: darkBrown,
          boxShadow: [
            BoxShadow(
              color: darkBrown.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://images.pexels.com/photos/29372727/pexels-photo-29372727.jpeg',
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: darkBrown);
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    Colors.transparent,
                    darkBrown.withValues(alpha: 0.35),
                    darkBrown.withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.38, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.17),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '♡  QAMQORLYQ',
                      style: TextStyle(
                        color: Color(0xFFC5F2D8),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  const SizedBox(
                    width: 245,
                    child: Text(
                      'Сіз жалғыз емессіз!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(
                    width: 220,
                    child: Text(
                      'Қамқорлық пен қолдау әрдайым жаныңызда.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  ElevatedButton.icon(
                    onPressed: _openRequests,
                    icon: const Icon(
                      Icons.favorite_rounded,
                      size: 17,
                    ),
                    label: const Text(
                      'Көмек сұрау',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightCream,
                      foregroundColor: darkBrown,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CAREGIVER DASHBOARD

  Widget _buildCaregiverContent(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Қош келдіңіз, $name!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _todayDate(),
                style: const TextStyle(
                  color: softBrown,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Бүгін бір адамның өміріне жақсылық сыйлай аласыз.',
                style: TextStyle(
                  color: softBrown,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: _buildCaregiverHero(),
        ),
        const SizedBox(height: 28),
        _sectionTitle(
          'Көмек жұмыстары',
          'Өтініштеріңізді басқарыңыз',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            children: [
              _buildWideAction(
                icon: Icons.assignment_outlined,
                title: 'Жаңа өтініштер',
                subtitle: 'Көмек күтіп отырған адамдар',
                onTap: _openRequests,
              ),
              const SizedBox(height: 12),
              _buildWideAction(
                icon: Icons.task_alt_rounded,
                title: 'Қабылданған өтініштер',
                subtitle: 'Орындап жатқан тапсырмаларыңыз',
                onTap: _openRequests,
              ),
              const SizedBox(height: 12),
              _buildWideAction(
                icon: Icons.calendar_month_rounded,
                title: 'Күнтізбе',
                subtitle: 'Көмек көрсету жоспары',
                onTap: _openPlan,
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        _buildAiBanner('caregiver'),
      ],
    );
  }

  // CAREGIVER HERO

  Widget _buildCaregiverHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          colors: [darkBrown, caramel],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            color: Color(0xFFC5F2D8),
            size: 34,
          ),
          const SizedBox(height: 18),
          const Text(
            'Жақсылық жасау оңай',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Көмекке мұқтаж адамдардың өтініштерін қарап, қолдау көрсетіңіз.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _openRequests,
            style: ElevatedButton.styleFrom(
              backgroundColor: cream,
              foregroundColor: darkBrown,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text(
              'Өтініштерді қарау',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  // AI BANNER

  Widget _buildAiBanner(String role) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Material(
        color: darkBrown,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openAiAssistant(role),
          child: SizedBox(
            height: 205,
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  bottom: -35,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 190,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                Positioned(
                  right: 22,
                  top: 20,
                  child: Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      color: Color(0xFFC5F2D8),
                      size: 31,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'QAMQORLYQ AI',
                          style: TextStyle(
                            color: Color(0xFFC5F2D8),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(
                        width: 350,
                        child: Text(
                          'Сізге қалай көмектесе аламын?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Сұрағыңызды қойыңыз немесе көмек сұраңыз.',
                        style: TextStyle(
                          color: Color(0xFFE2F1E9),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cream,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'AI көмекшіні ашу',
                              style: TextStyle(
                                color: darkBrown,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: darkBrown,
                              size: 16,
                            ),
                          ],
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

  // DAILY PLAN

  Widget _buildPlanCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: _openPlan,
        borderRadius: BorderRadius.circular(23),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: lightCream,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: caramel,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Күнделікті жоспар',
                      style: TextStyle(
                        color: darkBrown,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Тапсырмалар мен еске салғыштарды бақылаңыз',
                      style: TextStyle(
                        color: softBrown,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: sand,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CARE WORLD TIPS

  Widget _buildTipsSection() {
    return Column(
      children: [
        _buildTipCard(
          icon: Icons.water_drop_rounded,
          title: 'Су ішуді ұмытпаңыз',
          subtitle: 'Күні бойы жеткілікті су ішуге көңіл бөліңіз.',
        ),
        const SizedBox(height: 11),
        _buildTipCard(
          icon: Icons.nature_people_rounded,
          title: 'Таза ауада серуендеңіз',
          subtitle: 'Өзіңізге қолайлы уақытта демалып қайтыңыз.',
        ),
        const SizedBox(height: 11),
        _buildTipCard(
          icon: Icons.favorite_rounded,
          title: 'Жақындарыңызбен сөйлесіңіз',
          subtitle: 'Жылы әңгіме көңіл күйіңізді көтеруі мүмкін.',
        ),
      ],
    );
  }

  Widget _buildTipCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: lightCream,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: caramel,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkBrown,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: softBrown,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // QUICK HELP CARD

  Widget _buildQuickHelpCard() {
    return Material(
      color: caramel,
      borderRadius: BorderRadius.circular(25),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openRequests,
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              const Icon(
                Icons.volunteer_activism_rounded,
                color: Colors.white,
                size: 38,
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Көмек қажет пе?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Өтініш қалдырып, қолдау алыңыз.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: softBrown,
            ),
          ),
        ],
      ),
    );
  }

  // WIDE ACTION

  Widget _buildWideAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: lightCream,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: caramel,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: darkBrown,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: softBrown,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: sand,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // BOTTOM NAVIGATION

  Widget _buildBottomNavigation(String role) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: darkBrown.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: lightCream,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);

          if (index == 0) {
            // Басты бет
          } else if (index == 1) {
            _openRequests();
          } else if (index == 2) {
            _openAiAssistant(role);
          } else if (index == 3) {
            _openPlan();
          } else if (index == 4) {
            _openProfile();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: darkBrown,
            ),
            label: 'Басты бет',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(
              Icons.assignment_rounded,
              color: darkBrown,
            ),
            label: 'Өтініштер',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(
              Icons.smart_toy_rounded,
              color: darkBrown,
            ),
            label: 'AI көмекші',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(
              Icons.calendar_month_rounded,
              color: darkBrown,
            ),
            label: 'Жоспар',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: darkBrown,
            ),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}