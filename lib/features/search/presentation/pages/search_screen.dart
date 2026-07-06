import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/services/supabase_service.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/global_zoom_fab.dart';
import '../../../citizen/home/pages/company_details_screen.dart';
import '../../../citizen/profile/pages/citizen_profile_screen.dart';
import '../../../home/presentation/pages/map_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategory, this.showBottomNavigation = true});

  final String? initialCategory;
  final bool showBottomNavigation;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _eliteGlowController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String? _selectedCategory;
  List<Map<String, dynamic>> _companies = [];
  bool _isLoading = true;


  void _onNavTap(int index) {
    HapticFeedback.lightImpact();
    if (index == 0) {
      Navigator.pushReplacementNamed(context, '/citizen_home');
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MapScreen(),
        ),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CitizenProfileScreen(),
        ),
      );
    }
  }

  Future<void> _loadCompanies() async {
    setState(() => _isLoading = true);
    try {
      final response = await SupabaseService()
          .client
          .from('funerarias')
          .select('id, nome, descricao, telefone, email, site, rua_avenida, numero, bairro, cidade, estado, horario_abertura, horario_fechamento, servicos, imagem, imagem_url, galeria_urls')
          .order('nome');

      final companies = (response as List<dynamic>)
          .map((item) => _mapFuneraria(item as Map<String, dynamic>))
          .toList();

      if (mounted) {
        setState(() {
          _companies = companies;
          _isLoading = false;
        });
      }
    } on PostgrestException catch (_) {
      if (mounted) setState(() => _isLoading = false);
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _mapFuneraria(Map<String, dynamic> row) {
    final street = row['rua_avenida']?.toString().trim() ?? '';
    final number = row['numero']?.toString().trim() ?? '';
    final neighborhood = row['bairro']?.toString().trim() ?? '';
    final city = row['cidade']?.toString().trim() ?? '';
    final state = row['estado']?.toString().trim() ?? '';
    final phone = row['telefone']?.toString().trim();
    final email = row['email']?.toString().trim();
    final site = row['site']?.toString().trim();
    final opening = row['horario_abertura']?.toString();
    final closing = row['horario_fechamento']?.toString();
    final services = (row['servicos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? <String>[];
    final addressParts = [
      if (street.isNotEmpty) street,
      if (number.isNotEmpty) number,
      if (neighborhood.isNotEmpty) neighborhood,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
    ];
    final is24h = (opening?.startsWith('00:00') ?? false) &&
        ((closing?.startsWith('23:59') ?? false) || (closing?.startsWith('23:58') ?? false));
    final hoursText = is24h
        ? 'Aberto 24 horas'
        : (opening != null && opening.length >= 5 && closing != null && closing.length >= 5
            ? '${opening.substring(0, 5)} às ${closing.substring(0, 5)}'
            : 'Horário não informado');
    return {
      'id': row['id'],
      'name': row['nome']?.toString() ?? 'Funerária',
      'category': 'Serviços Funerários',
      'rating': 0.0,
      'reviews': 0,
      'phone': (phone != null && phone.isNotEmpty) ? phone : 'Não informado',
      'address': addressParts.isEmpty ? 'Endereço não informado' : addressParts.join(' - '),
      'image': _resolveImage(row),
      'is24h': is24h,
      'description': row['descricao']?.toString() ?? 'Sem descrição disponível.',
      'website': (site != null && site.isNotEmpty) ? site : '',
      'services': services,
      'hours': hoursText,
      'email': (email != null && email.isNotEmpty) ? email : '',
      'tags': <String>[],
    };
  }

  String _resolveImage(Map<String, dynamic> row) {
    final imagem = row['imagem']?.toString() ?? '';
    if (imagem.startsWith('http')) return imagem;

    final imagemUrl = row['imagem_url']?.toString() ?? '';
    if (imagemUrl.startsWith('http')) return imagemUrl;

    final galeria = row['galeria_urls'];
    if (galeria is List && galeria.isNotEmpty) {
      final first = galeria.first.toString();
      if (first.startsWith('http')) return first;
    }

    return '';
  }

  List<Map<String, dynamic>> get _filteredCompanies {
    return _companies.where((company) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = query.isEmpty ||
          company['name'].toString().toLowerCase().contains(query) ||
          company['address'].toString().toLowerCase().contains(query) ||
          company['category'].toString().toLowerCase().contains(query) ||
          company['services'].toString().toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == null || company['category'] == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _eliteGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _loadCompanies();
  }

  @override
  void dispose() {
    _eliteGlowController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.t;

    return Scaffold(
      backgroundColor: AppColors.deepBlack,
      floatingActionButton: const GlobalZoomFAB(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            
            // Search Section
            _buildSearchSection(strings),
            
            // Results Section
            Expanded(
              child: _buildResultsSection(context, strings),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNavigation
          ? Semantics(
              label: 'Barra de navegação inferior',
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.deepBlack,
                  border: Border(
                    top: BorderSide(color: AppColors.gold.withOpacity(0.3)),
                  ),
                ),
                child: BottomNavigationBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  type: BottomNavigationBarType.fixed,
                  currentIndex: 1,
                  selectedItemColor: AppColors.gold,
                  unselectedItemColor: AppColors.lightGray,
                  onTap: _onNavTap,
                  items: [
                    BottomNavigationBarItem(
                      icon: Semantics(
                        label: 'Ícone de casa',
                        child: const Icon(Icons.home),
                      ),
                      label: strings.text('home_nav'),
                    ),
                    BottomNavigationBarItem(
                      icon: Semantics(
                        label: 'Ícone de lupa',
                        child: const Icon(Icons.search),
                      ),
                      label: strings.text('search_nav'),
                    ),
                    BottomNavigationBarItem(
                      icon: Semantics(
                        label: 'Ícone de mapa',
                        child: const Icon(Icons.map_outlined),
                      ),
                      label: 'Mapa',
                    ),
                    BottomNavigationBarItem(
                      icon: Semantics(
                        label: 'Ícone de pessoa',
                        child: const Icon(Icons.person),
                      ),
                      label: strings.text('profile_nav'),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    final bool showBack = widget.initialCategory != null;
    return Semantics(
      label: 'Cabeçalho da tela de busca',
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button (only when navigated from subcategory)
            if (showBack)
              Semantics(
                button: true,
                label: 'Voltar',
                hint: 'Toque para voltar para a tela anterior',
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.graphiteGray,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                    ),
                    child: Semantics(
                      label: 'Ícone de voltar',
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppColors.gold,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: 40, height: 40),
            
            // Logo
            Semantics(
              label: 'Logo VIRAR',
              header: true,
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ExcludeSemantics(
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                      child: const Icon(
                        Icons.local_florist,
                        color: AppColors.deepBlack,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'VIRAR CONECTA',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40, height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(AppLocalizations strings) {
    return Semantics(
      label: 'Seção de busca',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesquisar funerária',
              style: TextStyle(
                color: AppColors.softWhite,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Busque por nome, endereço ou serviço',
              style: TextStyle(
                color: AppColors.lightGold,
                fontSize: 14,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16),
            // Search Bar
            Semantics(
              textField: true,
              label: 'Campo de busca de funerárias',
              hint: 'Digite para buscar por nome, endereço ou serviço',
              value: _searchController.text.isEmpty ? 'Vazio' : _searchController.text,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.graphiteGray,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => setState(() => _isSearching = true),
                  style: const TextStyle(
                    color: AppColors.lightGold,
                    fontFamily: 'Poppins',
                  ),
                  decoration: InputDecoration(
                    hintText: strings.text('search_city_neighborhood'),
                    hintStyle: TextStyle(
                      color: AppColors.lightGold.withOpacity(0.6),
                      fontFamily: 'Poppins',
                    ),
                    prefixIcon: Semantics(
                      label: 'Ícone de lupa',
                      child: const Icon(
                        Icons.search,
                        color: AppColors.lightGold,
                      ),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? Semantics(
                          button: true,
                          label: 'Limpar busca',
                          hint: 'Toque para limpar o texto da busca',
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _searchController.clear();
                            setState(() {
                              _isSearching = false;
                            });
                          },
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              _searchController.clear();
                              setState(() {
                                _isSearching = false;
                              });
                            },
                            child: const Icon(
                              Icons.clear,
                              color: AppColors.lightGold,
                            ),
                          ),
                        )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection(BuildContext context, AppLocalizations strings) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColors.gold.withOpacity(0.8),
        ),
      );
    }

    final results = _filteredCompanies;

    if (results.isEmpty) {
      return Semantics(
        label: 'Nenhuma funerária encontrada',
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.graphiteGray,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Semantics(
                  label: 'Ícone de busca sem resultados',
                  child: Icon(
                    Icons.search_off,
                    size: 48,
                    color: AppColors.gold.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  strings.text('no_companies_found_category'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.softWhite,
                    fontSize: 16,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tente usar outro nome ou serviço',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.lightGold.withOpacity(0.8),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: 'Resultados da busca, ${results.length} empresas encontradas',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              label: '${results.length} empresas encontradas',
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  '${results.length} empresas encontradas',
                  style: TextStyle(
                    color: AppColors.lightGold,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: results.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final company = results[index];
                  return _buildCompanyCard(context, company, index + 1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches(AppLocalizations strings) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buscas recentes',
            style: TextStyle(
              color: AppColors.softWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 16),
          // Recent searches placeholder
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.graphiteGray,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 48,
                  color: AppColors.gold.withOpacity(0.6),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nenhuma busca recente',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.softWhite,
                    fontSize: 16,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Suas buscas aparecerão aqui',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.lightGold.withOpacity(0.8),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyCard(BuildContext context, Map<String, dynamic> company, int index) {
    final bool isElite = company['detailLayout'] == 'elite';
    final String eliteLabel = isElite ? ', plano Elite' : '';

    final Widget cardContent = Container(
      decoration: BoxDecoration(
        color: AppColors.graphiteGray,
        borderRadius: BorderRadius.circular(16),
        border: isElite ? null : Border.all(color: AppColors.gold.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SizedBox(
              width: double.infinity,
              height: 160,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    label: 'Foto de ${company['name']}',
                    image: true,
                    child: CachedNetworkImage(
                      imageUrl: company['image'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Semantics(
                        label: 'Carregando imagem',
                        child: Container(
                          color: AppColors.gold.withOpacity(0.12),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Semantics(
                        label: 'Imagem não disponível',
                        child: Container(
                          color: AppColors.gold.withOpacity(0.12),
                          child: Center(
                            child: Icon(
                              Icons.business,
                              size: 48,
                              color: AppColors.gold.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isElite)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              const Color(0xFFEBB249).withOpacity(0.25),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (isElite)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Semantics(
                        label: 'Badge Elite',
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFEBB249),
                                Color(0xFFF5D98A),
                                Color(0xFFEBB249),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.gold.withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Semantics(
                                label: 'Troféu',
                                child: const Icon(
                                  Icons.workspace_premium,
                                  color: AppColors.gold,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'ELITE',
                                style: const TextStyle(
                                  color: AppColors.deepBlack,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Poppins',
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company['name'],
                  style: TextStyle(
                    color: isElite ? AppColors.gold : AppColors.softWhite,
                    fontSize: isElite ? 19 : 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                if (isElite) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Semantics(
                        label: 'Verificado',
                        child: Icon(
                          Icons.verified,
                          color: AppColors.gold,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Empresa verificada • Plano Elite',
                        style: TextStyle(
                          color: AppColors.lightGold,
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    Widget finalCard = cardContent;

    if (isElite) {
      finalCard = AnimatedBuilder(
        animation: _eliteGlowController,
        builder: (context, child) {
          final double glowValue = _eliteGlowController.value;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.25 + 0.25 * sin(glowValue * 2 * pi)),
                  blurRadius: 16 + 8 * sin(glowValue * 2 * pi).abs(),
                  spreadRadius: 1 + 2 * sin(glowValue * 2 * pi).abs(),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _EliteShimmerBorderPainter(
                progress: glowValue,
                borderRadius: 16,
                strokeWidth: 2.5,
              ),
              child: child,
            ),
          );
        },
        child: cardContent,
      );
    }

    return Semantics(
      button: true,
      label: '${company['name']}, ${company['category']}$eliteLabel. Toque para ver detalhes.',
      hint: 'Card de funerária, toque para acessar informações completas',
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CompanyDetailsScreen(company: company),
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CompanyDetailsScreen(company: company),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isElite ? 6 : 0),
          child: finalCard,
        ),
      ),
    );
  }
}

class _EliteShimmerBorderPainter extends CustomPainter {
  final double progress;
  final double borderRadius;
  final double strokeWidth;

  _EliteShimmerBorderPainter({
    required this.progress,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(borderRadius),
    );

    // Animated sweep gradient that rotates around the border
    final sweepShader = SweepGradient(
      startAngle: 0,
      endAngle: 2 * pi,
      transform: GradientRotation(progress * 2 * pi),
      colors: const [
        Color(0xFFEBB249),
        Color(0xFFF5D98A),
        Color(0xFFFFFFFF),
        Color(0xFFF5D98A),
        Color(0xFFEBB249),
        Color(0xFFD4983D),
        Color(0xFFEBB249),
      ],
      stops: const [0.0, 0.15, 0.3, 0.45, 0.6, 0.8, 1.0],
    ).createShader(rect);

    final paint = Paint()
      ..shader = sweepShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _EliteShimmerBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
