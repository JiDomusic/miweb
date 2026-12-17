import 'dart:async';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class ProductsSection extends StatefulWidget {
  final bool isDesktop;
  final bool isEn;

  const ProductsSection({
    super.key,
    required this.isDesktop,
    required this.isEn,
  });

  @override
  State<ProductsSection> createState() => _ProductsSectionState();
}

class _ProductsSectionState extends State<ProductsSection> {
  final _bellaColorController = PageController();
  final _jukeboxController = PageController();
  int _bellaColorPage = 0;
  int _jukeboxPage = 0;
  Timer? _bellaColorTimer;
  Timer? _jukeboxTimer;

  static const _whatsappBase = 'https://wa.me/3413363551';
  static const _instagramUrl = 'https://www.instagram.com/programacion_jj';
  static const _instagramReelUrl = 'https://www.instagram.com/reel/DWCBR1hEXZw/?igsh=MWhkcGtiZTdjYXJieA==';

  /// Las dos fotos de barbero (banco de imágenes) salieron: mostraban un local
  /// ajeno, no el producto. En su lugar va el landing propio de Juke-Box.
  final _bellaColorImages = const [
    'assets/images/bellacolor_promo_new.jpg',
    'assets/images/bellacolor3.jpg',
    'assets/images/bellacolor2.jpg',
    'assets/images/bellacolor_vertical.png',
    'assets/images/jukebox_landing1.jpg',
    'assets/images/jukebox_landing2.jpg',
  ];

  // Reserva JJ ya no tiene carrusel: va una sola foto del landing nuevo,
  // clickeable, con el link debajo.

  /// Juke-Box va con su PROPIO landing, el de la paleta de colores
  /// ("Probá la luz" / "Elegí tu corte como elegías un tema").
  /// Antes acá había una foto de un barbero de banco de imágenes, que no
  /// mostraba el producto ni el branding.
  final _jukeboxImages = const [
    'assets/images/jukebox_landing1.jpg',
    'assets/images/jukebox_landing2.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _bellaColorTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_bellaColorController.hasClients) {
        final next = (_bellaColorPage + 1) % _bellaColorImages.length;
        _bellaColorController.animateToPage(next,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut);
      }
    });
    _jukeboxTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_jukeboxController.hasClients) {
        final next = (_jukeboxPage + 1) % _jukeboxImages.length;
        _jukeboxController.animateToPage(next,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _bellaColorTimer?.cancel();
    _jukeboxTimer?.cancel();
    _bellaColorController.dispose();
    _jukeboxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final isDesktop = widget.isDesktop;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: isDesktop ? 80 : 50,
      ),
      decoration: const BoxDecoration(
        color: AppColors.accentSoft,
        border: Border(
          top: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Text(
            isEn ? 'OUR PRODUCTS' : 'NUESTROS PRODUCTOS',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isEn
                ? 'Ready-to-use solutions for your business'
                : 'Soluciones listas para tu negocio',
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 36 : 28,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
          SizedBox(height: isDesktop ? 50 : 32),

          // Product cards
          // Tope de ancho: sin esto, en un monitor grande cada tarjeta se iba
          // a 900 px y las capturas de celular quedaban desproporcionadas.
          isDesktop
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildReservasCard(isDesktop, isEn)),
                        const SizedBox(width: 32),
                        Expanded(child: _buildBellaColorCard(isDesktop, isEn)),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    _buildReservasCard(isDesktop, isEn),
                    const SizedBox(height: 32),
                    _buildBellaColorCard(isDesktop, isEn),
                  ],
                ),

          SizedBox(height: isDesktop ? 50 : 32),
          Text(
            isEn ? 'FOR BARBERS & LADY BARBERS' : 'PARA BARBEROS Y LADY BARBER',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isEn
                ? 'Juke Box Reserva - For barbers & lady barbers'
                : 'Juke Box Reserva - Para barberos y lady barber',
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 36 : 28,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
          SizedBox(height: isDesktop ? 50 : 32),

          // Acotada y centrada: es una captura de celular. A ancho completo
          // con proporción 9/16 quedaba enorme en desktop y la imagen se
          // estiraba al triple de su tamaño real.
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 460 : double.infinity,
              ),
              child: _buildJukeBoxCard(isDesktop, isEn),
            ),
          ),
        ],
      ),
    );
  }

  // ─── RESERVAS JJ ───────────────────────────────────────────

  Widget _buildReservasCard(bool isDesktop, bool isEn) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // UNA sola foto del landing nuevo, sin carrusel: se toca y abre
          // reserva-jj.web.app. Antes rotaban 5 capturas y el que miraba no
          // llegaba a ver ninguna entera.
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            // Alto FIJO en vez de proporción 9/16: son capturas de celular y
            // en una tarjeta ancha de escritorio el 9/16 las estiraba a más de
            // 1500 px de alto, mostrando solo el encabezado enorme.
            child: SizedBox(
              height: isDesktop ? 380 : 300,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _launchURL('https://reserva-jj.web.app/'),
                  child: Container(
                    color: const Color(0xFFFBF8F3),
                    child: Image.asset(
                      'assets/images/reservas_landing1.jpg',
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    isEn ? 'Restaurants' : 'Restaurantes',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFE53935),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title + logo nuevo de la marca (el JJ RESERVA en rojo pleno,
                // el mismo que usa el landing).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo_reservas_jj_nuevo.png',
                      height: 38,
                      filterQuality: FilterQuality.high,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Reservas JJ',
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isEn ? 'System made in Rosario' : 'Sistema hecho en Rosario',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  isEn
                      ? 'Automatic reservation system for restaurants. Smart schedule management with remaining capacity control. Your customers book online, you manage everything from one place.'
                      : 'Sistema de reservas automático para restaurantes. Manejo inteligente de horarios con control de capacidad restante. Tus clientes reservan online, vos gestionás todo desde un solo lugar.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),

                // Features
                _featureItem(Icons.schedule,
                    isEn ? 'Smart scheduling' : 'Horarios inteligentes'),
                _featureItem(Icons.people,
                    isEn ? 'Capacity management' : 'Gestión de capacidad'),
                _featureItem(
                    Icons.auto_awesome,
                    isEn
                        ? 'Automatic reservations'
                        : 'Reservas automáticas 24/7'),
                _featureItem(Icons.restaurant_menu,
                    isEn ? 'Digital menu' : 'Menú digital integrado'),
                _featureItem(Icons.color_lens,
                    isEn ? 'Your style, your brand' : 'Tu local, tu estilo'),
                _featureItem(Icons.chat,
                    isEn ? 'Integrated WhatsApp' : 'WhatsApp integrado'),

                const SizedBox(height: 24),

                // Link
                _buildProductLink(
                  'https://reserva-jj.web.app/',
                  'reserva-jj.web.app',
                  const Color(0xFFE53935),
                ),
                const SizedBox(height: 10),
                // Instagram
                _buildInstagramLink(),

                const SizedBox(height: 24),

                // Hecho en Argentina
                _buildMadeInArgentina(isEn),

                const SizedBox(height: 20),

                // CTA - 15 días gratis
                _buildFreeTrial(
                  isEn ? 'Try 15 days free' : 'Probá 15 días gratis',
                  isEn
                      ? 'Set up your schedules, manage capacity, and launch your restaurant online. Programación JJ will activate your link.'
                      : 'Tené la paciencia para configurar tus horarios, gestionar la capacidad y lanzar tu restaurante online. Programación JJ te activa el link.',
                  isEn
                      ? 'Hi! I want to try Reservas JJ free for 15 days'
                      : 'Hola! Quiero probar Reservas JJ por 15 días gratis',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── BELLA COLOR ───────────────────────────────────────────

  Widget _buildBellaColorCard(bool isDesktop, bool isEn) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image carousel
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            // Alto FIJO en vez de proporción 9/16: son capturas de celular y
            // en una tarjeta ancha de escritorio el 9/16 las estiraba a más de
            // 1500 px de alto, mostrando solo el encabezado enorme.
            child: SizedBox(
              height: isDesktop ? 380 : 300,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _bellaColorController,
                    onPageChanged: (i) =>
                        setState(() => _bellaColorPage = i),
                    itemCount: _bellaColorImages.length,
                    itemBuilder: (context, i) {
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => _showImageDialog(_bellaColorImages[i]),
                          child: Image.asset(
                            _bellaColorImages[i],
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),
                      );
                    },
                  ),
                  // Dots indicator
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _bellaColorImages.length,
                        (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _bellaColorPage == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _bellaColorPage == i
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Navigation arrows
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(child: _carouselArrow(Icons.chevron_left, () {
                      _bellaColorController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    })),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(child: _carouselArrow(Icons.chevron_right, () {
                      _bellaColorController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    })),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD600).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    isEn ? 'Beauty Salons' : 'Salones de Belleza',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFD4A800),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  'Bella Color',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEn ? 'System made in Rosario' : 'Sistema hecho en Rosario',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  isEn
                      ? 'Appointment management for beauty salons and barbershops. Advance payments to avoid cancellations, automatic reminders, and confirmed appointments. Take care of every detail in your salon.'
                      : 'Gestión de citas para salones de belleza y barberías. Cobros anticipados para evitar cancelaciones, recordatorios automáticos y citas confirmadas. Cuidá cada detalle de tu salón.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),

                // Features
                _featureItem(Icons.payment,
                    isEn ? 'Advance payments' : 'Cobros anticipados'),
                _featureItem(Icons.notifications_active,
                    isEn ? 'Automatic reminders' : 'Recordatorios automáticos'),
                _featureItem(Icons.event_available,
                    isEn ? 'Confirmed appointments' : 'Citas confirmadas'),
                _featureItem(Icons.content_cut,
                    isEn ? 'Men & women salons' : 'Salones masculinos y femeninos'),
                _featureItem(Icons.list_alt,
                    isEn ? 'Full service catalog' : 'Catálogo completo de servicios'),

                const SizedBox(height: 24),

                // Links
                _buildProductLink(
                  'https://bella-color.web.app/',
                  'bella-color.web.app',
                  const Color(0xFFD4A800),
                ),
                const SizedBox(height: 10),
                _buildInstagramLink(),

                const SizedBox(height: 24),

                // Hecho en Argentina
                _buildMadeInArgentina(isEn),

                const SizedBox(height: 20),

                // CTA - 15 días gratis
                _buildFreeTrial(
                  isEn ? 'Try 15 days free' : 'Probá 15 días gratis',
                  isEn
                      ? 'List all your services and take care of every detail in your salon. Programación JJ will activate your link.'
                      : 'Desglosá todos tus servicios y cuidá cada detalle de tu salón. Programación JJ te activa el link.',
                  isEn
                      ? 'Hi! I want to try Bella Color free for 15 days'
                      : 'Hola! Quiero probar Bella Color por 15 días gratis',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── JUKE BOX (BARBERÍAS) ─────────────────────────────────

  Widget _buildJukeBoxCard(bool isDesktop, bool isEn) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carrusel con el landing propio de Juke-Box (paleta de colores).
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            // Alto FIJO en vez de proporción 9/16: son capturas de celular y
            // en una tarjeta ancha de escritorio el 9/16 las estiraba a más de
            // 1500 px de alto, mostrando solo el encabezado enorme.
            child: SizedBox(
              height: isDesktop ? 380 : 300,
              child: Container(
                color: Colors.white,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _jukeboxController,
                      onPageChanged: (i) => setState(() => _jukeboxPage = i),
                      itemCount: _jukeboxImages.length,
                      itemBuilder: (context, i) {
                        return MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => _showImageDialog(_jukeboxImages[i]),
                            // contain y no cover: son capturas de pantalla, si
                            // se recortan se pierde justo la paleta de colores.
                            child: Image.asset(
                              _jukeboxImages[i],
                              fit: BoxFit.contain,
                              width: double.infinity,
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _jukeboxImages.length,
                          (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _jukeboxPage == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _jukeboxPage == i
                                  ? const Color(0xFF53466D)
                                  : const Color(0xFF53466D).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    isEn ? 'Barbers & lady barbers' : 'Barberías y lady barber',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1a1a1a),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  'Juke Box Reserva',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEn ? 'Created for barbers and lady barbers' : 'Una app creada para barberos y lady barber',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  isEn
                      ? 'Pick your haircut the way you used to pick a song: every service has its code, you choose it and the booking is done. Each barbershop sets its own colour, background and typeface, so no two look alike.'
                      : 'Elegí tu corte como elegías un tema: cada servicio tiene su código, lo elegís y el turno queda. Cada barbería define su color, su fondo y su letra, así ningún local queda igual a otro.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),

                // Features
                _featureItem(Icons.payment,
                    isEn ? 'Advance payments' : 'Cobros anticipados'),
                _featureItem(Icons.notifications_active,
                    isEn ? 'Automatic reminders' : 'Recordatorios automáticos'),
                _featureItem(Icons.event_available,
                    isEn ? 'Confirmed appointments' : 'Citas confirmadas'),
                _featureItem(Icons.style,
                    isEn ? 'Breaking Bad aesthetic' : 'Estética Breaking Bad'),
                _featureItem(Icons.music_note,
                    isEn ? 'Music & vibe integrated' : 'Música y ambiente integrado'),

                const SizedBox(height: 24),

                // Manual guide
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF1a1a1a).withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description,
                              size: 20,
                              color: const Color(0xFF1a1a1a).withOpacity(0.7)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isEn
                                  ? 'Complete Barbershop Guide'
                                  : 'Guía Completa de Barbería',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isEn
                            ? 'Download the manual to understand how to set up your barbershop system'
                            : 'Descargá el manual para entender cómo configurar tu sistema de barbería',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            html.window.open(
                                'assets/images/manual_barberia.pdf', '_blank');
                          },
                          child: Row(
                            children: [
                              Icon(Icons.download,
                                  size: 16,
                                  color: const Color(0xFF1a1a1a)),
                              const SizedBox(width: 6),
                              Text(
                                isEn ? 'Download PDF' : 'Descargar PDF',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1a1a1a),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Link
                _buildProductLink(
                  'https://juke-box-reserva.web.app/',
                  'juke-box-reserva.web.app',
                  const Color(0xFF1a1a1a),
                ),

                const SizedBox(height: 24),

                // Hecho en Argentina
                _buildMadeInArgentina(isEn),

                const SizedBox(height: 20),

                // CTA - 15 días gratis
                _buildFreeTrial(
                  isEn ? 'Try 15 days free' : 'Probá 15 días gratis',
                  isEn
                      ? 'Set up your staff, services, and style your barbershop. Programación JJ will activate your link.'
                      : 'Configurá tu personal, servicios y estiliza tu barbería. Programación JJ te activa el link.',
                  isEn
                      ? 'Hi! I want to try Juke Box Reserva free for 15 days'
                      : 'Hola! Quiero probar Juke Box Reserva por 15 días gratis',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── SHARED WIDGETS ────────────────────────────────────────

  Widget _featureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFD4A800)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.ink,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productTag(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _carouselArrow(IconData icon, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: AppColors.ink),
        ),
      ),
    );
  }

  Widget _buildInstagramLink() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launchURL(_instagramUrl),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.instagram,
                size: 14, color: Color(0xFFE1306C)),
            const SizedBox(width: 8),
            Text(
              '@programacion_jj',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE1306C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductLink(String url, String label, Color color) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launchURL(url),
        child: Row(
          children: [
            Icon(Icons.link, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
                decoration: TextDecoration.underline,
                decorationColor: color,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_outward, size: 14, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildFreeTrial(
      String title, String description, String waMessage) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF25D366), Color(0xFF128C7E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _launchURL(
                '$_whatsappBase?text=${Uri.encodeComponent(waMessage)}',
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FaIcon(FontAwesomeIcons.whatsapp,
                        size: 20, color: Color(0xFF25D366)),
                    const SizedBox(width: 10),
                    Text(
                      widget.isEn
                          ? 'Subscribe via WhatsApp'
                          : 'Suscribite por WhatsApp',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF25D366),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              widget.isEn
                  ? 'Programación JJ will activate your link and help you with onboarding'
                  : 'Programación JJ te activa el link y te ayuda con el onboarding',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.white.withOpacity(0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMadeInArgentina(bool isEn) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🇦🇷', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Text(
            isEn ? 'Made in Argentina' : 'Hecho en Argentina',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 10),
          const Text('🇦🇷', style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }

  void _showImageDialog(String imagePath) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.of(ctx).pop(),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 24, color: AppColors.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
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
