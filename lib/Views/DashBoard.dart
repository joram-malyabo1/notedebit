// lib/Views/DashBoard.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Colors/ColorsApps.dart';
import '../Annimations/DelayedAnimations.dart';
import '../block/theme_bloc.dart';
import '../block/theme_event.dart';
import '../block/theme_state.dart';
import 'Identification_Assujetti_Page.dart';
import 'ListeNotesPage.dart';
import 'LoginPage.dart';

// Nouveaux imports des pages créées
import 'DroitsOrdonnancesPage.dart';
import 'RecettesEncaisseesPage.dart';
import 'NotesSouffrancePage.dart';
import 'NouveauxUtilisateursPage.dart';

class DashboardNoteDebutPage extends StatefulWidget {
  final String agentNom;
  final String agentRole;
  final String agentTelephone;
  final String centrePerception;
  final Map<String, dynamic> serviceTaxes;

  const DashboardNoteDebutPage({
    Key? key,
    required this.agentNom,
    required this.agentRole,
    required this.agentTelephone,
    required this.centrePerception,
    required this.serviceTaxes,
  }) : super(key: key);

  @override
  State<DashboardNoteDebutPage> createState() => _DashboardNoteDebutPageState();
}

class _DashboardNoteDebutPageState extends State<DashboardNoteDebutPage> {
  int _animationKey = 0;

  Color get _bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get _cardBgColor => Theme.of(context).cardColor;
  Color get _textPrimaryColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
  Color get _textSecondaryColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
  Color get _borderColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2D3748) : AppColors.textSecondary.withOpacity(0.08);
  Color get _drawerBgColor => Theme.of(context).cardColor;

  final LinearGradient _appGradient = const LinearGradient(
    colors: [
      AppColors.secondary,
      AppColors.primary,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  void _triggerReanimation() {
    setState(() {
      _animationKey++;
    });
  }

  // Methode générique pour appliquer des transitions fluides et réanimer le Dashboard lors du retour
  void _navigateToPage(Widget page) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var slideTween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var fadeTween = Tween<double>(begin: 0.0, end: 1.0);

          return SlideTransition(
            position: animation.drive(slideTween),
            child: FadeTransition(opacity: animation.drive(fadeTween), child: child),
          );
        },
      ),
    );
    _triggerReanimation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      drawer: _buildDrawer(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.transparent,
        elevation: 0,
        hoverElevation: 0,
        focusElevation: 0,
        highlightElevation: 0,
        onPressed: () => _navigateToPage(
          IdentificationAssujettiPage(
            agentTelephone: widget.agentTelephone,
            agentNom: widget.agentNom,
            serviceTaxes: widget.serviceTaxes,
          ),
        ),
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          decoration: BoxDecoration(
            gradient: _appGradient,
            borderRadius: BorderRadius.circular(35),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.add_circle_outline,
                color: AppColors.white,
                size: 24,
              ),
              SizedBox(width: 10),
              Text(
                "NOUVELLE NOTE DE DÉBIT",
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: HeaderWaveClipper(),
              child: Container(
                height: 280,
                decoration: BoxDecoration(gradient: _appGradient),
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: -30,
            child: Opacity(
              opacity: 0.1,
              child: ClipPolygon(
                sides: 6,
                child: Container(
                  width: 180,
                  height: 180,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -50,
            child: Opacity(
              opacity: 0.05,
              child: ClipPolygon(
                sides: 5,
                child: Container(
                  width: 150,
                  height: 150,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderSection(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Center(
                          child: Text(
                            "STATISTIQUES GLOBALES",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: _textSecondaryColor,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                      Center(child: _buildStatsGrid()),
                      const SizedBox(height: 120),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: false,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppColors.white, size: 28),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Text(
            "Direction Générale des Recettes Du Nord-Kivu",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.white,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "DGRNK - NORD-KIVU",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE2F3EB),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return DelayedAnimation(
      key: ValueKey("header_$_animationKey"),
      delay: 200,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 28),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.agentRole.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE2F3EB),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.agentNom,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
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

  Widget _buildStatsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.05,
        children: [
          GestureDetector(
            onTap: () => _navigateToPage(ListeNotesPage(agentTelephone: widget.agentTelephone)),
            child: _statCard(
                "Note de débit",
                "1.2M \$",
                Icons.account_balance_wallet_outlined,
                Colors.amber.shade700,
                400
            ),
          ),
          GestureDetector(
            onTap: () => _navigateToPage(DroitsOrdonnancesPage(agentTelephone: widget.agentTelephone)),
            child: _statCard(
                "Droits ordonnancés",
                "450K \$",
                Icons.assignment_turned_in_outlined,
                const Color(0xFF1A237E),
                500
            ),
          ),
          GestureDetector(
            onTap: () => _navigateToPage(RecettesEncaisseesPage(agentTelephone: widget.agentTelephone)),
            child: _statCard(
                "Recettes encaissées",
                "128K \$",
                Icons.trending_up_rounded,
                Colors.orange.shade800,
                600
            ),
          ),
          GestureDetector(
            onTap: () => _navigateToPage(NotesSouffrancePage(agentTelephone: widget.agentTelephone)),
            child: _statCard(
                "Notes en souffrance",
                "88K \$",
                Icons.hourglass_empty_rounded,
                Colors.red.shade700,
                700
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color color, int delay) {
    return DelayedAnimation(
      key: ValueKey("stat_${title}_$_animationKey"),
      delay: delay,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _cardBgColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark ? Colors.black.withOpacity(0.2) : AppColors.black.withOpacity(0.04),
              blurRadius: 14,
              offset: const Offset(0, 6),
            )
          ],
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  val,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: _textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: _textSecondaryColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: _drawerBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(gradient: _appGradient),
            accountName: Text(
              widget.agentNom,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(
              "${widget.agentRole} | ${widget.agentTelephone}",
              style: const TextStyle(color: Color(0xFFE2F3EB)),
            ),
            currentAccountPicture: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                backgroundColor: AppColors.white,
                child: Icon(Icons.account_balance, color: AppColors.primary, size: 30),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(
                    Icons.home_outlined,
                    "Accueil",
                    true,
                    color: Colors.teal,
                    onTap: () => Navigator.pop(context)
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerSectionTitle("RAPPORT"),
                _drawerItem(
                    Icons.list_alt,
                    "Notes de débit",
                    false,
                    color: Colors.amber.shade700,
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(ListeNotesPage(agentTelephone: widget.agentTelephone));
                    }
                ),
                _drawerItem(
                    Icons.assignment_turned_in_outlined,
                    "Droits Ordonancés",
                    false,
                    color: const Color(0xFF1A237E),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(DroitsOrdonnancesPage(agentTelephone: widget.agentTelephone));
                    }
                ),
                _drawerItem(
                    Icons.trending_up_rounded,
                    "Recettes Encaissées",
                    false,
                    color: Colors.orange.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(RecettesEncaisseesPage(agentTelephone: widget.agentTelephone));
                    }
                ),
                _drawerItem(
                  Icons.history_toggle_off,
                  "Notes en Souffrance",
                  false,
                  color: Colors.red.shade700,
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToPage(NotesSouffrancePage(agentTelephone: widget.agentTelephone));
                  },
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerSectionTitle("PARAMÈTRES"),
                _drawerItem(
                    Icons.settings_outlined,
                    "Configuration",
                    false,
                    color: Colors.blueGrey,
                    onTap: () {}
                ),
                _drawerItem(
                    Icons.people_outline,
                    "Nouveaux Utilisateurs",
                    false,
                    color: Colors.cyan.shade700,
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(const NouveauxUtilisateursPage());
                    }
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerItem(
                    Icons.logout,
                    "Déconnexion",
                    false,
                    color: AppColors.error,
                    isError: true,
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPhonePage()),
                            (route) => false,
                      );
                    }
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerSectionTitle("AFFICHAGE"),

                BlocBuilder<ThemeBloc, ThemeState>(
                  builder: (context, state) {
                    final isDark = state.themeData.brightness == Brightness.dark;
                    return SwitchListTile(
                      secondary: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: isDark ? Colors.amber : Colors.blueGrey,
                      ),
                      title: Text(
                        isDark ? "Mode Sombre" : "Mode Clair",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textPrimaryColor,
                        ),
                      ),
                      value: isDark,
                      activeColor: AppColors.primary,
                      onChanged: (bool value) {
                        context.read<ThemeBloc>().add(ToggleThemeEvent());
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 18, top: 10, bottom: 5),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: _textSecondaryColor,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _drawerItem(
      IconData icon,
      String title,
      bool selected, {
        required Color color,
        bool isError = false,
        required VoidCallback onTap
      }) {
    Color itemColor = isError
        ? AppColors.error
        : (selected ? AppColors.primary : _textPrimaryColor);

    return ListTile(
      selected: selected,
      selectedTileColor: AppColors.primary.withOpacity(0.05),
      leading: Icon(
          icon,
          color: isError ? AppColors.error : color
      ),
      title: Text(
        title,
        style: TextStyle(
          color: itemColor,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }
}

class HeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 60);

    var firstControlPoint = Offset(size.width / 2.2, size.height);
    var firstEndPoint = Offset(size.width, size.height - 50);

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class ClipPolygon extends StatelessWidget {
  final int sides;
  final Widget child;

  const ClipPolygon({Key? key, required this.sides, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      child: child,
      clipper: PolygonClipper(sides),
    );
  }
}

class PolygonClipper extends CustomClipper<Path> {
  final int sides;

  PolygonClipper(this.sides);

  @override
  Path getClip(Size size) {
    Path path = Path();
    if (sides < 3) return path;

    if (sides == 6) {
      path.moveTo(size.width * 0.25, 0);
      path.lineTo(size.width * 0.75, 0);
      path.lineTo(size.width, size.height * 0.5);
      path.lineTo(size.width * 0.75, size.height);
      path.lineTo(size.width * 0.25, size.height);
      path.lineTo(0, size.height * 0.5);
    } else {
      path.moveTo(size.width * 0.5, 0);
      path.lineTo(size.width, size.height * 0.38);
      path.lineTo(size.width * 0.82, size.height);
      path.lineTo(size.width * 0.18, size.height);
      path.lineTo(0, size.height * 0.38);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}