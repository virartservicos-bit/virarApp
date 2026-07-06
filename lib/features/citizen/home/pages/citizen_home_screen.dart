import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/global_zoom_fab.dart';
import '../../../../../core/services/profile_service.dart';
import '../../../../../core/services/supabase_service.dart';
import 'company_details_screen.dart';
import '../../profile/pages/citizen_profile_screen.dart';
import '../../../../../features/products/presentation/pages/carrinho_screen.dart';
import '../../../../../features/products/presentation/providers/carrinho_provider.dart';
import '../../../../../features/home/presentation/pages/map_screen.dart';
import '../../../../../features/search/presentation/pages/search_screen.dart';

class CitizenHomeScreen extends ConsumerStatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  ConsumerState<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends ConsumerState<CitizenHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Todos';
  bool _hasShownWelcomeSnackBar = false;
  String? _snackBarMessage;
  Timer? _snackBarTimer;
  
  final List<String> _categories = [
    'Todos',
    'Serviços Funerários',
    'Velório e Cerimônia',
    'Flores e Homenagens',
    'Cemitério e Sepultamento',
    // 'Documentação',
    'Documentação e Burocracia',
    'Apoio à Família',
    // 'Família',
    // 'Transporte',
    'Transporte Funerário',
    // 'Pós-Falecimento',
    'Serviços Pós-Falecimento',
    // 'Manutenção',
    'Manutenção de Túmulos',
    // 'Memorial',
    'Memorial Digital',
    'Memoriais e Lápides',
    // 'Planejamento',
    'Planejamento Antecipado',
    'Buffet para Velório e Cerimônias',
    'Artigos Religiosos e Espirituais',
    'Transmissão ao Vivo',
    'Serviços Funerários para Pets 🐾',
  ];

  final Map<String, String> _categoryToBaseCategory = {
    'Serviços Funerários': 'Serviços Funerários',
    'Velório e Cerimônia': 'Velório e Cerimônia',
    'Flores e Homenagens': 'Flores e Homenagens',
    'Cemitério e Sepultamento': 'Cemitério e Sepultamento',
    'Documentação': 'Serviços Funerários',
    'Documentação e Burocracia': 'Serviços Funerários',
    'Apoio à Família': 'Velório e Cerimônia',
    'Família': 'Velório e Cerimônia',
    'Transporte': 'Serviços Funerários',
    'Transporte Funerário': 'Serviços Funerários',
    'Pós-Falecimento': 'Cemitério e Sepultamento',
    'Serviços Pós-Falecimento': 'Cemitério e Sepultamento',
    'Manutenção': 'Cemitério e Sepultamento',
    'Manutenção de Túmulos': 'Cemitério e Sepultamento',
    'Memorial': 'Cemitério e Sepultamento',
    'Memorial Digital': 'Cemitério e Sepultamento',
    'Memoriais e Lápides': 'Cemitério e Sepultamento',
    'Planejamento': 'Serviços Funerários',
    'Planejamento Antecipado': 'Serviços Funerários',
    'Buffet para Velório e Cerimônias': 'Velório e Cerimônia',
    'Artigos Religiosos e Espirituais': 'Artigos Religiosos e Espirituais',
    'Transmissão ao Vivo': 'Transmissão ao Vivo',
    'Serviços Funerários para Pets 🐾': 'Serviços Funerários para Pets 🐾',
  };

  List<Map<String, dynamic>> _companies = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get _filteredCompanies {
    var filtered = _companies.where((company) {
      final matchesSearch = company['name'].toString().toLowerCase().contains(_searchController.text.toLowerCase());
      final selectedBaseCategory = _categoryToBaseCategory[_selectedCategory] ?? _selectedCategory;
      final matchesCategory = _selectedCategory == 'Todos' || company['category'] == selectedBaseCategory;
      return matchesSearch && matchesCategory;
    }).toList();
    
    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _loadCompanies();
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasShownWelcomeSnackBar) return;
    _hasShownWelcomeSnackBar = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSnackBarMessage('Bem-vindo ao VIRAR! Explore os serviços disponíveis.');
    });
  }

  void _showSnackBarMessage(String message) {
    if (!mounted) return;

    _snackBarTimer?.cancel();
    setState(() {
      _snackBarMessage = message;
    });

    _snackBarTimer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      setState(() {
        _snackBarMessage = null;
      });
    });
  }

  @override
  void dispose() {
    _snackBarTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const GlobalZoomFAB(),
      bottomNavigationBar: _buildBottomNavigation(),
      body: Stack(
        children: [
          Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1614),
                Color(0xFF2D2420),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            'VIRAR CONECTA',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          // Ícone do carrinho
                          Consumer(
                            builder: (context, ref, child) {
                              final carrinhoCount = ref.watch(carrinhoCountProvider);
                              
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const CarrinhoScreen(),
                                    ),
                                  );
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.gold.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.shopping_cart_outlined,
                                        color: AppColors.gold,
                                      ),
                                    ),
                                    if (carrinhoCount > 0)
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 18,
                                            minHeight: 18,
                                          ),
                                          child: Text(
                                            carrinhoCount > 99 ? '99+' : carrinhoCount.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _navigateToProfile,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                color: AppColors.gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Column(
                        children: [
                          const Text(
                            'Bem-vindo, Cidadão!',
                            style: TextStyle(
                              color: AppColors.softWhite,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Encontre os melhores serviços funerários',
                            style: TextStyle(
                              color: AppColors.lightGray.withOpacity(0.8),
                              fontSize: 16,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                    style: const TextStyle(
                      color: AppColors.softWhite,
                      fontFamily: 'Poppins',
                    ),
                    decoration: InputDecoration(
                      hintText: 'Buscar empresas...',
                      hintStyle: TextStyle(
                        color: AppColors.lightGray.withOpacity(0.6),
                        fontFamily: 'Poppins',
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.gold,
                      ),
                      filled: true,
                      fillColor: AppColors.darkBrown.withOpacity(0.6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = category == _selectedCategory;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = category),
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.gold : AppColors.darkBrown.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected ? const Color(0xFF1A1614) : AppColors.softWhite,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                      : _filteredCompanies.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    color: AppColors.lightGray.withOpacity(0.6),
                                    size: 48,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Nenhuma empresa encontrada',
                                    style: TextStyle(
                                      color: AppColors.lightGray.withOpacity(0.8),
                                      fontSize: 16,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              itemCount: _filteredCompanies.length,
                              itemBuilder: (context, index) {
                                final company = _filteredCompanies[index];
                                return _buildCompanyCard(company);
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
          if (_snackBarMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _snackBarMessage!,
                          style: const TextStyle(
                            color: Color(0xFF1A1614),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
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

  Widget _buildCompanyCard(Map<String, dynamic> company) {
    return GestureDetector(
      onTap: () => _navigateToCompanyDetails(company),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.darkBrown.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.gold.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Image
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                image: company['image'].toString().startsWith('http')
                    ? DecorationImage(
                        image: NetworkImage(company['image']),
                        fit: BoxFit.cover,
                        onError: (error, stackTrace) {},
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  if (!company['image'].toString().startsWith('http'))
                    Center(
                      child: Icon(
                        Icons.business,
                        color: AppColors.gold.withOpacity(0.4),
                        size: 48,
                      ),
                    ),
                  if (company['is24h'] == true)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '24h',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          
            // Company Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          company['name'],
                          style: const TextStyle(
                            color: AppColors.softWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          company['category'],
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    company['description'],
                    style: TextStyle(
                      color: AppColors.lightGray.withOpacity(0.8),
                      fontSize: 14,
                      fontFamily: 'Poppins',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      // Rating
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppColors.gold,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            company['rating'].toString(),
                            style: const TextStyle(
                              color: AppColors.softWhite,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${company['reviews']})',
                            style: TextStyle(
                              color: AppColors.lightGray.withOpacity(0.8),
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                      
                      const Spacer(),
                      
                      // Phone
                      Row(
                        children: [
                          Icon(
                            Icons.phone,
                            color: AppColors.gold.withOpacity(0.8),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            company['phone'],
                            style: TextStyle(
                              color: AppColors.lightGray.withOpacity(0.8),
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showCompanyDetails(company),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.gold),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Ver Detalhes',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _contactCompany(company),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: const Color(0xFF1A1614),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Contatar',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: AppColors.darkBrown,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 24),
            
            const Text(
              'Menu Cidadão',
              style: TextStyle(
                color: AppColors.softWhite,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
            
            const SizedBox(height: 24),
            
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppColors.gold),
              title: const Text(
                'Meu Perfil',
                style: TextStyle(
                  color: AppColors.softWhite,
                  fontFamily: 'Poppins',
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(parentContext).push(
                  MaterialPageRoute(
                    builder: (context) => const CitizenProfileScreen(),
                  ),
                );
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.history, color: AppColors.gold),
              title: const Text(
                'Histórico',
                style: TextStyle(
                  color: AppColors.softWhite,
                  fontFamily: 'Poppins',
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to history
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.settings, color: AppColors.gold),
              title: const Text(
                'Configurações',
                style: TextStyle(
                  color: AppColors.softWhite,
                  fontFamily: 'Poppins',
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to settings
              },
            ),
            
            const SizedBox(height: 16),
            
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Sair',
                style: TextStyle(
                  color: Colors.red,
                  fontFamily: 'Poppins',
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ProfileService().clearProfileType();
                // TODO: Sign out from AuthProvider
                Navigator.pushReplacementNamed(parentContext, '/profile-selection');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCompanyDetails(Map<String, dynamic> company) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkBrown,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Company Name
                Text(
                  company['name'],
                  style: const TextStyle(
                    color: AppColors.softWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Category and Rating
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        company['category'],
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          company['rating'].toString(),
                          style: const TextStyle(
                            color: AppColors.softWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${company['reviews']} avaliações)',
                          style: TextStyle(
                            color: AppColors.lightGray.withOpacity(0.8),
                            fontSize: 14,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Contact Info
                _buildInfoRow(Icons.phone, company['phone']),
                _buildInfoRow(Icons.location_on, company['address']),
                
                const SizedBox(height: 24),
                
                // Description
                const Text(
                  'Sobre a empresa',
                  style: TextStyle(
                    color: AppColors.softWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  ),
                ),
                
                const SizedBox(height: 12),
                
                Text(
                  company['description'],
                  style: TextStyle(
                    color: AppColors.lightGray.withOpacity(0.8),
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    height: 1.5,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _contactCompany(company);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.gold),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Ligar Agora',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          // TODO: Navigate to booking/scheduling
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: const Color(0xFF1A1614),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Agendar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.gold,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: AppColors.lightGray.withOpacity(0.8),
              fontSize: 16,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  void _contactCompany(Map<String, dynamic> company) {
    _showSnackBarMessage('Ligando para ${company['phone']}...');
  }

  void _navigateToCompanyDetails(Map<String, dynamic> company) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompanyDetailsScreen(company: company),
      ),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitizenProfileScreen(),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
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
        currentIndex: 0,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.lightGray,
        onTap: _onNavTap,
        items: [
          BottomNavigationBarItem(
            icon: Semantics(
              label: 'Ícone de casa',
              child: const Icon(Icons.home),
            ),
            label: 'INÍCIO',
          ),
          BottomNavigationBarItem(
            icon: Semantics(
              label: 'Ícone de lupa',
              child: const Icon(Icons.search),
            ),
            label: 'BUSCAR',
          ),
          BottomNavigationBarItem(
            icon: Semantics(
              label: 'Ícone de mapa',
              child: const Icon(Icons.map_outlined),
            ),
            label: 'MAPA',
          ),
          BottomNavigationBarItem(
            icon: Semantics(
              label: 'Ícone de pessoa',
              child: const Icon(Icons.person),
            ),
            label: 'PERFIL',
          ),
        ],
      ),
    );
  }

  void _onNavTap(int index) {
    HapticFeedback.lightImpact();
    if (index == 0) {
      // Já está na home
    } else if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SearchScreen(),
        ),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MapScreen(),
        ),
      );
    } else if (index == 3) {
      _navigateToProfile();
    }
  }
}
