import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/global_zoom_fab.dart';
import '../../../search/presentation/pages/search_screen.dart';

// ── SUBCATEGORIES DATA ────────────────────────────────────────────────────────

const Map<String, Map<String, dynamic>> _subcategoriesData = {
  'Serviços Funerários': {
    'description': 'Escolha o tipo de serviço desejado para encontrar as melhores opções para você.',
    'subcategories': [
      {'name': 'Funerárias Completas', 'description': 'Empresas especializadas em serviços funerários completos.'},
      {'name': 'Tanatopraxia', 'description': 'Preparação e conservação do corpo para o velório.'},
      {'name': 'Embalsamamento', 'description': 'Técnica de preservação para translados e velórios prolongados.'},
      {'name': 'Pacotes Funerários', 'description': 'Serviços completos com condições especiais para sua família.'},
      {'name': 'Funeral Econômico', 'description': 'Serviços acessíveis sem abrir mão do respeito e da dignidade.'},
    ],
  },
  'Velório e Cerimônia': {
    'description': 'Encontre espaços e serviços para homenagear e despedir-se com dignidade.',
    'subcategories': [
      {'name': 'Salas de Velório', 'description': 'Espaços para velórios e cerimônias de despedida.'},
      {'name': 'Capelas Mortuárias', 'description': 'Capelas para cerimônias religiosas e não religiosas.'},
      {'name': 'Ornamentação', 'description': 'Decoração floral e temática para cerimônias.'},
      {'name': 'Música para Cerimônia', 'description': 'Músicos e conjuntos para homenagens musicais.'},
      {'name': 'Transmissão Online', 'description': 'Transmissão ao vivo para familiares à distância.'},
    ],
  },
  'Flores e Homenagens': {
    'description': 'Arranjos florais, coroas e homenagens personalizadas para a cerimônia.',
    'subcategories': [
      {'name': 'Coroas de Flores', 'description': 'Arranjos tradicionais para velórios e cemitérios.'},
      {'name': 'Arranjos Florais', 'description': 'Decoração floral personalizada para cerimônias.'},
      {'name': 'Faixas de Homenagem', 'description': 'Faixas personalizadas com mensagens de despedida.'},
      {'name': 'Entrega Expressa', 'description': 'Entrega rápida diretamente no local da cerimônia.'},
      {'name': 'Plantas e Vasos', 'description': 'Presentes florais duradouros para a família.'},
    ],
  },
  'Cemitério e Sepultamento': {
    'description': 'Opções de sepultamento e cremação com respeito e dignidade.',
    'subcategories': [
      {'name': 'Cemitérios', 'description': 'Cemitérios públicos e privados na sua região.'},
      {'name': 'Jazigos', 'description': 'Aquisição e locação de jazigos para sua família.'},
      {'name': 'Sepultamento', 'description': 'Serviços completos de sepultamento com dignidade.'},
      {'name': 'Cremação', 'description': 'Serviços de cremação e urnas para guarda de cinzas.'},
      {'name': 'Columbários', 'description': 'Espaços para guarda de urnas e cinzas.'},
      {'name': 'Nichos para Cinzas', 'description': 'Nichos individuais e coletivos para cinzas.'},
    ],
  },
  'Documentação e Burocracia': {
    'description': 'Assessoria completa para regularização de documentos após o falecimento.',
    'subcategories': [
      {'name': 'Assessoria Documental', 'description': 'Apoio completo na regularização pós-óbito.'},
      {'name': 'Inventário Judicial', 'description': 'Processo judicial para partilha de bens.'},
      {'name': 'Inventário Extrajudicial', 'description': 'Inventário simplificado em cartório.'},
      {'name': 'Pensão por Morte', 'description': 'Orientação para solicitação de benefícios previdenciários.'},
      {'name': 'Regularização de Documentos', 'description': 'Certidões, atestados e demais documentos necessários.'},
      {'name': 'Cartórios', 'description': 'Serviços cartoriais especializados em documentação.'},
      {'name': 'Contabilidade', 'description': 'Serviços contábeis para inventário e partilha de bens.'},
    ],
  },
  'Apoio à Família': {
    'description': 'Suporte emocional e psicológico para famílias em momento de luto.',
    'subcategories': [
      {'name': 'Psicólogo Especializado em Luto', 'description': 'Atendimento psicológico focado no processo de luto.'},
      {'name': 'Terapeuta Especializado em Luto', 'description': 'Terapia para superação do luto com acompanhamento.'},
      {'name': 'Grupos de Apoio ao Luto', 'description': 'Grupos coletivos de apoio e compartilhamento de experiências.'},
    ],
  },
  'Transporte Funerário': {
    'description': 'Translado do ente querido com segurança, cuidado e respeito.',
    'subcategories': [
      {'name': 'Translado Municipal', 'description': 'Transporte dentro da cidade com agilidade e respeito.'},
      {'name': 'Translado Intermunicipal', 'description': 'Transporte entre cidades do mesmo estado.'},
      {'name': 'Translado Interestadual', 'description': 'Transporte do ente querido entre estados brasileiros.'},
      {'name': 'Translado Internacional', 'description': 'Transporte para outros países com toda a documentação.'},
      {'name': 'Repatriação Internacional', 'description': 'Retorno ao país de origem com suporte completo.'},
    ],
  },
  'Serviços Pós-Falecimento': {
    'description': 'Serviços para organização e cuidado do espaço após o falecimento.',
    'subcategories': [
      {'name': 'Limpeza Residencial', 'description': 'Higienização completa do imóvel após o falecimento.'},
      {'name': 'Organização de Pertences', 'description': 'Separação e organização de bens e objetos pessoais.'},
      {'name': 'Retirada de Móveis', 'description': 'Retirada e destinação de móveis e utensílios.'},
      {'name': 'Frete e Transporte', 'description': 'Transporte de bens para familiares ou para doação.'},
      {'name': 'Guarda de Bens', 'description': 'Armazenamento temporário de bens e documentos.'},
    ],
  },
  'Manutenção de Túmulos': {
    'description': 'Conservação e cuidado de túmulos, jazigos e lápides com dedicação.',
    'subcategories': [
      {'name': 'Limpeza e Conservação', 'description': 'Higienização e conservação de túmulos e jazigos.'},
      {'name': 'Colocação de Flores', 'description': 'Serviço periódico de flores e ornamentação no túmulo.'},
      {'name': 'Manutenção Periódica', 'description': 'Visitas regulares para cuidado contínuo do espaço.'},
    ],
  },
  'Memorial Digital': {
    'description': 'Homenageie e preserve a memória do seu ente querido no ambiente digital.',
    'subcategories': [
      {'name': 'Página Memorial', 'description': 'Crie uma página dedicada à memória do ente querido.'},
      {'name': 'Álbum de Fotos', 'description': 'Álbum digital com fotos e recordações especiais.'},
      {'name': 'Vídeos de Homenagem', 'description': 'Produção de vídeos com os momentos mais marcantes.'},
      {'name': 'Livro de Condolências', 'description': 'Espaço online para mensagens e condolências.'},
      {'name': 'QR Code Memorial', 'description': 'QR Code para acesso ao memorial diretamente no túmulo.'},
    ],
  },
  'Memoriais e Lápides': {
    'description': 'Criação e restauração de memoriais, lápides e placas comemorativas.',
    'subcategories': [
      {'name': 'Mármore', 'description': 'Lápides e memoriais em mármore de alta qualidade.'},
      {'name': 'Granito', 'description': 'Opções em granito para durabilidade e elegância.'},
      {'name': 'Gravação de Nomes', 'description': 'Gravação de nomes, datas e mensagens personalizadas.'},
      {'name': 'Recuperação de Inscrições', 'description': 'Restauração de inscrições apagadas ou danificadas.'},
      {'name': 'Restauração de Lápides', 'description': 'Recuperação e reforma de lápides deterioradas.'},
    ],
  },
  'Planejamento Antecipado': {
    'description': 'Planeje com antecedência e garanta tranquilidade à sua família no futuro.',
    'subcategories': [
      {'name': 'Plano Funerário', 'description': 'Contrate antecipadamente serviços funerários completos.'},
      {'name': 'Seguro Funeral', 'description': 'Proteção financeira para despesas funerárias futuras.'},
      {'name': 'Compra de Jazigo', 'description': 'Aquisição antecipada de jazigo ou nicho.'},
      {'name': 'Planejamento Patrimonial', 'description': 'Organização de bens e heranças com suporte jurídico.'},
      {'name': 'Testamento', 'description': 'Elaboração de testamento com orientação especializada.'},
      {'name': 'Diretivas Antecipadas', 'description': 'Registro das suas vontades para situações futuras.'},
    ],
  },
  'Buffet para Velório e Cerimônias': {
    'description': 'Serviços de buffet e alimentação para velórios e cerimônias fúnebres.',
    'subcategories': [
      {'name': 'Café e Lanches', 'description': 'Bebidas quentes, frias e lanches para os presentes.'},
      {'name': 'Refeições Completas', 'description': 'Almoço ou jantar para familiares na cerimônia.'},
      {'name': 'Salgados e Doces', 'description': 'Finos e salgados para recepção e homenagem.'},
      {'name': 'Entrega no Local', 'description': 'Entrega direta na funerária ou espaço de cerimônia.'},
    ],
  },
  'Artigos Religiosos e Espirituais': {
    'description': 'Artigos religiosos e espirituais para cerimônias e práticas de fé.',
    'subcategories': [
      {'name': 'Artigos Católicos', 'description': 'Velas, terços, imagens e artigos religiosos católicos.'},
      {'name': 'Artigos Evangélicos', 'description': 'Bíblias, livros e artigos religiosos evangélicos.'},
      {'name': 'Artigos Espíritas', 'description': 'Livros, flores e artigos para práticas espíritas.'},
      {'name': 'Artigos de Umbanda', 'description': 'Velas, ervas e artigos para rituais de Umbanda.'},
      {'name': 'Artigos de Candomblé', 'description': 'Elementos e artigos para cerimônias de Candomblé.'},
      {'name': 'Artigos Budistas', 'description': 'Incensos, estátuas e artigos para práticas budistas.'},
      {'name': 'Outros Artigos Religiosos e Espirituais', 'description': 'Artigos de outras religiões e práticas espirituais.'},
    ],
  },
  'Transmissão ao Vivo': {
    'description': 'Transmissão ao vivo de velórios e cerimônias para familiares à distância.',
    'subcategories': [],
  },
  'Serviços Funerários para Pets': {
    'description': 'Serviços especializados para homenagear seu companheiro com todo o carinho.',
    'subcategories': [
      {'name': 'Cremação com Devolução das Cinzas', 'description': 'Cremação individual com entrega das cinzas para a família.'},
      {'name': 'Cremação sem Devolução das Cinzas', 'description': 'Cremação coletiva com descarte responsável.'},
      {'name': 'Sepultamento para Pets', 'description': 'Jazigos e espaços dedicados a animais de estimação.'},
      {'name': 'Transporte Funerário para Pets', 'description': 'Translado do animal com cuidado e respeito.'},
      {'name': 'Memorial para Pets', 'description': 'Espaços e produtos para preservar a memória do pet.'},
    ],
  },
};


// ── SUBCATEGORIES SCREEN ──────────────────────────────────────────────────────

class SubcategoriesScreen extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;

  const SubcategoriesScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
  });

  @override
  Widget build(BuildContext context) {
    final data = _subcategoriesData[categoryName];
    final description = data?['description'] as String? ?? '';
    final subcategories = (data?['subcategories'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    return Scaffold(
      backgroundColor: AppColors.deepBlack,
      floatingActionButton: const GlobalZoomFAB(),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildCategoryTitle(categoryName, description),
                        const SizedBox(height: 20),
                        ...subcategories.asMap().entries.map((entry) {
                          final sub = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSubcategoryCard(
                              context,
                              name: sub['name'] as String,
                              description: sub['description'] as String,
                            ),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
              'assets/images/Gemini_Generated_Image_2rcf452rcf452rcf.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF120F0D).withOpacity(0.72),
              const Color(0xFF1A1614).withOpacity(0.88),
              const Color(0xFF1A1614).withOpacity(0.96),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.graphiteGray.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.gold,
                    size: 18,
                  ),
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Subcategorias',
                    style: TextStyle(
                      color: AppColors.softWhite,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.gold.withOpacity(0.35),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.spa_outlined,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.gold.withOpacity(0.35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTitle(String name, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3B2B10), Color(0xFF221913)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.gold.withOpacity(0.5),
                ),
              ),
              child: Icon(
                Icons.category_outlined,
                color: AppColors.gold,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: AppColors.softWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              color: AppColors.softWhite.withOpacity(0.65),
              fontSize: 13,
              fontFamily: 'Poppins',
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSubcategoryCard(
    BuildContext context, {
    required String name,
    required String description,
  }) {
    return Semantics(
      button: true,
      label: name,
      hint: 'Toque para ver estabelecimentos com $name',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchScreen(
                initialCategory: categoryName,
                showBottomNavigation: false,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A1F12), Color(0xFF1E1810)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.gold.withOpacity(0.28),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: AppColors.softWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: AppColors.softWhite.withOpacity(0.60),
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.gold.withOpacity(0.35),
                  ),
                ),
                child: const Icon(
                  Icons.chevron_right,
                  color: AppColors.gold,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
