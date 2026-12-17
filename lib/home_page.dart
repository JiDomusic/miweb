import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'dart:html' as html;
import 'language_provider.dart';
import 'widgets/language_toggle.dart';
import 'widgets/products_section.dart';
import 'theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isHoveringCTA = false;
  bool _isHoveringDemo = false;
  bool _isHoveringDietetica = false;
  int _hoveredProject = -1;

  static const _whatsappUrl = 'https://wa.me/5493413363551';
  static const _instagramUrl = 'https://www.instagram.com/programacion_jj';
  static const _demoUrl = 'https://bella-color.web.app';
  static const _presupuestoText = 'Hola! Quiero un presupuesto para mi salón/barbería';

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final screenSize = MediaQuery.of(context).size;
        final isDesktop = screenSize.width > 1024;
        final isEn = languageProvider.isEnglish;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(isDesktop, isEn),
                    _buildAboutSection(isDesktop, isEn),
                    _buildTestimonialsSection(isDesktop, isEn),
                    ProductsSection(isDesktop: isDesktop, isEn: isEn),
                    _buildServicesSection(isDesktop, isEn),
                    _buildPricingSection(isDesktop, isEn),
                    _buildProjectsSection(context, isDesktop, isEn),
                    _buildCTASection(isDesktop, isEn),
                    _buildFooter(context, isDesktop, isEn),
                  ],
                ),
              ),
              _buildNavBar(context, isDesktop, isEn),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavBar(BuildContext context, bool isDesktop, bool isEn) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        color: AppColors.background,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 60 : 20,
          vertical: 16,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _launchURL(_instagramUrl),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(FontAwesomeIcons.instagram, size: 16, color: AppColors.ink),
                    const SizedBox(width: 6),
                    Text(
                      '@programacionjj',
                      style: GoogleFonts.inter(
                        fontSize: isDesktop ? 16 : 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                if (isDesktop) ...[
                  _navLink(isEn ? 'Projects' : 'Proyectos', () => Navigator.pushNamed(context, '/proyectos')),
                  const SizedBox(width: 24),
                  _navLink(isEn ? 'Contact' : 'Contacto', () => Navigator.pushNamed(context, '/contacto')),
                  const SizedBox(width: 24),
                ],
                const LanguageToggle(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _navLink(String label, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isDesktop, bool isEn) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 60 : 24,
        isDesktop ? 140 : 100,
        isDesktop ? 60 : 24,
        isDesktop ? 120 : 80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              'Fullstack Developer',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
                letterSpacing: 1,
              ),
            ),
          ),
          SizedBox(height: isDesktop ? 40 : 32),

          // Headline grande
          Text(
            isEn
                ? 'Systems that grow\nyour business.'
                : 'Sistemas que hacen\ncrecer tu negocio.',
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 56 : 40,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
              height: 1.0,
              letterSpacing: -2,
            ),
          ),
          SizedBox(height: isDesktop ? 28 : 20),

          // Subtítulo
          SizedBox(
            width: isDesktop ? 650 : double.infinity,
            child: Text(
              isEn
                  ? 'Apps for salons, barbershops and beauty businesses in Latin America. Online booking, payments, and management systems.'
                  : 'Apps para salones, barberías y negocios de belleza en Latinoamérica. Reservas online, pagos y sistemas de gestión.',
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 18 : 16,
                fontWeight: FontWeight.w400,
                color: AppColors.muted,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: isDesktop ? 36 : 28),

          // CTAs
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _isHoveringCTA = true),
                onExit: (_) => setState(() => _isHoveringCTA = false),
                child: GestureDetector(
                  onTap: () => _launchURL(_whatsappUrl),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                    decoration: BoxDecoration(
                      color: _isHoveringCTA ? AppColors.muted : AppColors.ink,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          isEn ? 'Request a quote' : 'Solicitar presupuesto',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _isHoveringDemo = true),
                onExit: (_) => setState(() => _isHoveringDemo = false),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/proyectos'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                    decoration: BoxDecoration(
                      color: _isHoveringDemo ? AppColors.accentSoft : Colors.transparent,
                      border: Border.all(color: AppColors.border, width: 1.5),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      isEn ? 'See projects' : 'Ver proyectos',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 60 : 40),

          // Social link
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _launchURL(_instagramUrl),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FaIcon(FontAwesomeIcons.instagram, size: 18, color: AppColors.muted),
                  const SizedBox(width: 10),
                  Text(
                    '@programacionjj',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(bool isDesktop, bool isEn) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'WHO WE ARE' : 'QUIÉNES SOMOS',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: isDesktop ? 40 : 24),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn
                            ? 'Built on friendship and the spirit of cooperation'
                            : 'Nacidos de la amistad y el espíritu del cooperativismo',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 32),
                      Text(
                        isEn
                            ? 'Programación JJ is born from the belief that things work better when we work together. We are freelance developers specialized in creating business management systems—not generic software, but real solutions tailored to each client.\n\nWe engage directly with you, listen to your needs, and build systems that actually solve your problems. You get real, accessible support: we talk, we understand your processes, and we walk with you every step of the way. Your peace of mind is our priority.\n\nWe maintain the security standards your business requires, combining professional tools, hands-on experience, and AI technology to create systems that grow with you. We work with clients ready to organize themselves and improve their operations—because a great system is a partnership between technology and genuine commitment.'
                            : 'Programación JJ nace de la amistad y el espíritu del cooperativismo. Creemos que las cosas salen mejor cuando trabajamos juntos, y queremos traer esa filosofía a nuestros clientes.\n\nSomos freelancers especializados en sistemas de gestión para negocios. No creamos software genérico: nos acercamos a cada cliente, escuchamos sus necesidades, y desarrollamos soluciones personalizadas que realmente funcionan.\n\nTe ofrecemos soporte real y accesible. No es un ticket en un formulario: nos contactamos, hablamos, entendemos tus procesos y te acompañamos en el camino. Para nosotros, tu tranquilidad es prioritaria.\n\nCumplimos con los estándares de seguridad necesarios para proteger tu negocio y tus datos. Combinamos herramientas profesionales, experiencia real y tecnología de IA para construir sistemas que escalan con tu empresa. Trabajamos con clientes dispuestos a organizarse, a mejorar sus procesos. Porque un buen sistema es una alianza entre la tecnología y el compromiso de hacerlo bien.',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.muted,
                          height: 1.8,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 60),
                Expanded(
                  flex: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 400,
                      color: AppColors.accentSoft,
                      child: Image.asset(
                        'assets/images/team_working.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.accentSoft,
                            child: Center(
                              child: Icon(Icons.image, size: 80, color: AppColors.muted),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn
                      ? 'Built on friendship and the spirit of cooperation'
                      : 'Nacidos de la amistad y el espíritu del cooperativismo',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/team_working.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 300,
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  isEn
                      ? 'Programación JJ is born from the belief that things work better when we work together. We are freelance developers specialized in creating business management systems—not generic software, but real solutions tailored to each client.\n\nWe engage directly with you, listen to your needs, and build systems that actually solve your problems. You get real, accessible support: we talk, we understand your processes, and we walk with you every step of the way. Your peace of mind is our priority.\n\nWe maintain the security standards your business requires, combining professional tools, hands-on experience, and AI technology to create systems that grow with you. We work with clients ready to organize themselves and improve their operations—because a great system is a partnership between technology and genuine commitment.'
                      : 'Programación JJ nace de la amistad y el espíritu del cooperativismo. Creemos que las cosas salen mejor cuando trabajamos juntos, y queremos traer esa filosofía a nuestros clientes.\n\nSomos freelancers especializados en sistemas de gestión para negocios. No creamos software genérico: nos acercamos a cada cliente, escuchamos sus necesidades, y desarrollamos soluciones personalizadas que realmente funcionan.\n\nTe ofrecemos soporte real y accesible. No es un ticket en un formulario: nos contactamos, hablamos, entendemos tus procesos y te acompañamos en el camino. Para nosotros, tu tranquilidad es prioritaria.\n\nCumplimos con los estándares de seguridad necesarios para proteger tu negocio y tus datos. Combinamos herramientas profesionales, experiencia real y tecnología de IA para construir sistemas que escalan con tu empresa. Trabajamos con clientes dispuestos a organizarse, a mejorar sus procesos. Porque un buen sistema es una alianza entre la tecnología y el compromiso de hacerlo bien.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                    height: 1.8,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTestimonialsSection(bool isDesktop, bool isEn) {
    final testimonials = [
      {
        'name': 'Estética',
        'role': isEn ? 'Beauty Salon Owner' : 'Dueña de Salón de Belleza',
        'text': isEn
            ? 'Exceptional service and support. The system has transformed how we manage our salon.'
            : 'Servicio y soporte excepcional. El sistema transformó cómo gestionamos nuestro salón.',
        'rating': 5,
      },
      {
        'name': 'Bella Color',
        'role': isEn ? 'Salon Manager' : 'Gerenta de Salón',
        'text': isEn
            ? 'Professional, responsive, and truly understands our business needs. Highly recommended.'
            : 'Profesional, responsivo y entiende realmente nuestras necesidades. Muy recomendado.',
        'rating': 5,
      },
      {
        'name': 'Reservas JJ',
        'role': isEn ? 'Restaurant Owner' : 'Dueño de Restaurante',
        'text': isEn
            ? 'Great support and attention to detail. We got our system up and running smoothly.'
            : 'Excelente soporte y atención al detalle. Nuestro sistema está funcionando perfectamente.',
        'rating': 5,
      },
      {
        'name': 'Alaía',
        'role': isEn ? 'Laser Clinic Manager' : 'Gerenta de Clínica Láser',
        'text': isEn
            ? 'They truly care about their clients. Every detail is handled with professionalism.'
            : 'Realmente se preocupan por sus clientes. Cada detalle es manejado con profesionalismo.',
        'rating': 5,
      },
      {
        'name': 'Billetera JJ',
        'role': isEn ? 'Fintech User' : 'Usuario de Fintech',
        'text': isEn
            ? 'Clear, intuitive interface and responsive team. Exactly what we needed.'
            : 'Interfaz clara, intuitiva y equipo responsivo. Exactamente lo que necesitábamos.',
        'rating': 5,
      },
      {
        'name': 'Laplace',
        'role': isEn ? 'Educational Institution' : 'Institución Educativa',
        'text': isEn
            ? 'Professional development partners who truly understand educational needs.'
            : 'Socios de desarrollo profesional que entienden las necesidades educativas.',
        'rating': 5,
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'TESTIMONIALS' : 'TESTIMONIOS',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: isDesktop ? 40 : 24),
          GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 3 : 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: isDesktop ? 3.0 : 3.2,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: testimonials.length,
            itemBuilder: (context, index) {
              final testimonial = testimonials[index];
              return _buildTestimonialCard(testimonial, isEn);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(Map<String, dynamic> testimonial, bool isEn) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      Icons.star_rounded,
                      size: 12,
                      color: i < testimonial['rating'] ? Colors.amber : AppColors.border,
                    );
                  }),
                ),
                SizedBox(height: 6),
                Text(
                  testimonial['text'],
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                testimonial['name'],
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              Text(
                testimonial['role'],
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection(bool isDesktop, bool isEn) {
    final services = [
      {
        'num': '01',
        'title': 'Frontend',
        'desc': isEn
            ? 'Web and mobile interfaces with Flutter. Responsive design, animations and optimal UX.'
            : 'Interfaces web y móviles con Flutter. Diseño responsivo, animaciones y UX óptima.',
        'tech': 'Flutter · Dart · UI/UX',
      },
      {
        'num': '02',
        'title': 'Backend',
        'desc': isEn
            ? 'APIs, databases, authentication and business logic. Real-time and scalable.'
            : 'APIs, bases de datos, autenticación y lógica de negocio. Tiempo real y escalable.',
        'tech': 'Firebase · Supabase · Node.js · SQL',
      },
      {
        'num': '03',
        'title': isEn ? 'AI & Cloud' : 'IA & Cloud',
        'desc': isEn
            ? 'AI integration, chatbots, cloud deployment and process automation.'
            : 'Integración de IA, chatbots, deploy en cloud y automatización de procesos.',
        'tech': 'OpenAI · Claude · Google Cloud',
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'WHAT I DO' : 'LO QUE HAGO',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: isDesktop ? 60 : 40),
          isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: services.asMap().entries.map((entry) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: entry.key < 2 ? 40 : 0),
                        child: _serviceItem(entry.value, isDesktop),
                      ),
                    );
                  }).toList(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: services.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 48),
                    child: _serviceItem(s, isDesktop),
                  )).toList(),
                ),
        ],
      ),
    );
  }

  Widget _serviceItem(Map<String, String> service, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          service['num']!,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          service['title']!,
          style: GoogleFonts.inter(
            fontSize: isDesktop ? 28 : 24,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          service['desc']!,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.muted,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          service['tech']!,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.ink,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPricingSection(bool isDesktop, bool isEn) {
    final plans = [
      {
        'icon': FontAwesomeIcons.briefcase,
        'title': isEn ? 'Hourly Work' : 'Trabajo por Hora',
        'price': 'USD 30',
        'period': isEn ? '/hour' : '/hora',
        'desc': isEn ? 'Perfect for consultations and small tasks' : 'Perfecto para consultas y tareas pequeñas',
      },
      {
        'icon': FontAwesomeIcons.wrench,
        'title': isEn ? 'Maintenance' : 'Mantenimiento',
        'price': 'USD 600',
        'period': isEn ? '/month' : '/mes',
        'desc': isEn ? 'Ongoing support and updates for your app' : 'Soporte continuo y actualizaciones de tu app',
      },
      {
        'icon': FontAwesomeIcons.rocket,
        'title': isEn ? 'Custom System' : 'Sistema a Medida',
        'price': isEn ? 'Quote' : 'Consultar',
        'period': '',
        'desc': isEn ? 'Full custom development for your business' : 'Desarrollo completo personalizado para tu negocio',
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'PLANS & PRICING' : 'PLANES Y PRECIOS',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: isDesktop ? 60 : 40),
          isDesktop
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: plans.map((plan) => _pricingCard(plan, isDesktop, isEn)).toList(),
                )
              : Column(
                  children: plans.asMap().entries.map((entry) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: entry.key < 2 ? 24 : 0),
                      child: _pricingCard(entry.value, isDesktop, isEn),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _pricingCard(Map<String, dynamic> plan, bool isDesktop, bool isEn) {
    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() {}),
        onExit: (_) => setState(() {}),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FaIcon(plan['icon'], size: 32, color: AppColors.ink),
              const SizedBox(height: 20),
              Text(
                plan['title'],
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    plan['price'],
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  if (plan['period']!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      plan['period'],
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Text(
                plan['desc'],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _launchURL(_whatsappUrl),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Center(
                      child: Text(
                        isEn ? 'Get started' : 'Comenzar',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsSection(BuildContext context, bool isDesktop, bool isEn) {
    final projects = [
      {
        'title': 'Laplace',
        'desc': isEn ? 'Student enrollment & fee management' : 'Inscripciones y gestión de cuotas',
        'url': 'https://laplace-web.web.app/',
        'tag': isEn ? 'Education' : 'Educación',
      },
      {
        'title': 'Luján Allemand',
        'desc': isEn ? 'Visual artist portfolio' : 'Portfolio de artista visual',
        'url': 'https://lujan-allemand.web.app',
        'tag': 'Portfolio',
      },
      {
        'title': 'Kraken',
        'desc': isEn ? 'Technical services' : 'Servicios técnicos',
        'url': 'https://krakenreparaciones.com/',
        'tag': isEn ? 'Business' : 'Negocio',
      },
      {
        'title': 'Dietética Centro',
        'desc': isEn ? 'Web service for health food stores in Argentina' : 'Servicio web para dietéticas en Argentina',
        'url': 'https://dietetica-centro.web.app/',
        'tag': isEn ? 'Business' : 'Negocio',
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEn ? 'Selected work' : 'Trabajos',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                  letterSpacing: 2,
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/proyectos'),
                  child: Row(
                    children: [
                      Text(
                        isEn ? 'View all' : 'Ver todos',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18, color: AppColors.ink),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 50 : 32),
          ...projects.asMap().entries.map((entry) {
            final index = entry.key;
            final project = entry.value;
            return _projectRow(project, index, isDesktop);
          }),
        ],
      ),
    );
  }

  Widget _projectRow(Map<String, String> project, int index, bool isDesktop) {
    final isHovered = _hoveredProject == index;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredProject = index),
      onExit: (_) => setState(() => _hoveredProject = -1),
      child: GestureDetector(
        onTap: () => _launchURL(project['url']!),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            vertical: isDesktop ? 32 : 24,
            horizontal: isHovered ? 20 : 0,
          ),
          decoration: BoxDecoration(
            color: isHovered ? AppColors.accentSoft : Colors.transparent,
            border: Border(bottom: BorderSide(color: AppColors.border)),
            borderRadius: BorderRadius.circular(isHovered ? 12 : 0),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  project['title']!,
                  style: GoogleFonts.inter(
                    fontSize: isDesktop ? 28 : 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              if (isDesktop)
                Expanded(
                  flex: 2,
                  child: Text(
                    project['desc']!,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  project['tag']!,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: isHovered ? 0.125 : 0,
                child: const Icon(Icons.arrow_outward, size: 20, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCTASection(bool isDesktop, bool isEn) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(isDesktop ? 60 : 24),
      padding: EdgeInsets.all(isDesktop ? 80 : 40),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Let\'s work together' : 'Trabajemos juntos',
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 56 : 36,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: isDesktop ? 500 : double.infinity,
            child: Text(
              isEn
                  ? 'Have a project in mind? Send me a message and I\'ll get back to you within 24 hours.'
                  : '¿Tenés un proyecto en mente? Enviame un mensaje y te respondo en 24 horas.',
              style: GoogleFonts.inter(
                fontSize: 18,
                color: Colors.white70,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _launchURL(_whatsappUrl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FaIcon(FontAwesomeIcons.whatsapp, color: AppColors.ink, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          'WhatsApp',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _launchURL(_instagramUrl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white30),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          '@programacionjj',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isDesktop, bool isEn) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '© 2026 Programación JJ',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.muted,
            ),
          ),
          Text(
            'Flutter & Firebase',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      try {
        html.window.open(url, '_blank');
      } catch (_) {}
    }
  }
}
