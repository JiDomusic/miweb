import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'language_provider.dart';

/// Portada nueva (nov 2026): fondo oscuro, letra Space Grotesk, títulos en
/// cápsulas, servicios 2x2. La portada anterior sigue en `#/anterior`.
class _C {
  static const fondo = Color(0xFF16181F);
  static const fondoAlto = Color(0xFF1C1F28);
  static const tinta = Color(0xFFF9F5F1);
  static const tintaSuave = Color(0xB3F9F5F1); // 70 %
  static const linea = Color(0x40F9F5F1); // 25 %
}

const _whatsappUrl = 'https://wa.me/5493413363551';
const _instagramUrl = 'https://www.instagram.com/programacion_jj';
const _mailUrl = 'mailto:dominguezmariajimena@gmail.com';

TextStyle _letra({
  double size = 16,
  FontWeight weight = FontWeight.w400,
  Color color = _C.tinta,
  double? spacing,
  double? height,
}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
      height: height,
    );

Future<void> _abrir(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class HomeEstudioPage extends StatefulWidget {
  const HomeEstudioPage({super.key});

  @override
  State<HomeEstudioPage> createState() => _HomeEstudioPageState();
}

class _HomeEstudioPageState extends State<HomeEstudioPage>
{
  final _scroll = ScrollController();
  final _keyServicios = GlobalKey();
  final _keyProyectos = GlobalKey();
  final _keyNosotros = GlobalKey();
  final _keyContacto = GlobalKey();
  // Deriva lenta del collage (ida y vuelta en 80 s). Se mueve a 15 cuadros
  // por segundo con un Timer, no a 60 con un AnimationController: son 3 px por
  // segundo, se ve igual y la compu no trabaja de más (17/12/2026). Si la
  // portada no está a la vista, no se actualiza.
  final _deriva = ValueNotifier<double>(0);
  final _reloj = Stopwatch()..start();
  Timer? _timerDeriva;
  bool _navConFondo = false;
  bool _menuAbierto = false;

  @override
  void initState() {
    super.initState();
    _timerDeriva = Timer.periodic(const Duration(milliseconds: 66), (_) {
      if (!mounted) return;
      if (_scroll.hasClients && _scroll.offset > MediaQuery.of(context).size.height) return;
      final t = (_reloj.elapsedMilliseconds % 80000) / 40000.0;
      _deriva.value = t <= 1 ? t : 2 - t;
    });
    _scroll.addListener(() {
      final conFondo = _scroll.offset > 40;
      if (conFondo != _navConFondo) setState(() => _navConFondo = conFondo);
    });
  }

  @override
  void dispose() {
    _timerDeriva?.cancel();
    _deriva.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _irA(GlobalKey key) {
    setState(() => _menuAbierto = false);
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final idioma = context.watch<LanguageProvider>();
    final en = idioma.isEnglish;
    final ancho = MediaQuery.of(context).size.width;
    final desktop = ancho > 900;

    return Scaffold(
      backgroundColor: _C.fondo,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                _Portada(
                  deriva: _deriva,
                  desktop: desktop,
                  en: en,
                  onProyectos: () => _irA(_keyProyectos),
                ),
                _Servicios(key: _keyServicios, desktop: desktop, en: en),
                _Proyectos(key: _keyProyectos, ancho: ancho, en: en),
                _Nosotros(key: _keyNosotros, desktop: desktop, en: en),
                _Contacto(key: _keyContacto, desktop: desktop, en: en),
                _Pie(en: en),
              ],
            ),
          ),
          _barra(desktop, en, idioma),
          if (_menuAbierto && !desktop) _menuCelular(en),
        ],
      ),
    );
  }

  List<(String, GlobalKey)> _items(bool en) => [
        (en ? 'SERVICES' : 'SERVICIOS', _keyServicios),
        (en ? 'PROJECTS' : 'PROYECTOS', _keyProyectos),
        (en ? 'ABOUT' : 'QUIÉNES SOMOS', _keyNosotros),
        (en ? 'CONTACT' : 'CONTACTO', _keyContacto),
      ];

  Widget _barra(bool desktop, bool en, LanguageProvider idioma) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: _barraContenido(desktop, en, idioma),
    );
  }

  Widget _barraContenido(bool desktop, bool en, LanguageProvider idioma) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      color: _navConFondo || _menuAbierto
          ? _C.fondo.withValues(alpha: 0.96)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: desktop ? 100 : 20,
        vertical: desktop ? 22 : 14,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            _Clic(
              onTap: () => _scroll.animateTo(0,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOutCubic),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: 'Programación',
                      style: _letra(size: desktop ? 22 : 19, spacing: -0.3)),
                  TextSpan(
                      text: 'JJ',
                      style: _letra(
                          size: desktop ? 22 : 19,
                          weight: FontWeight.w700,
                          spacing: -0.3)),
                ]),
              ),
            ),
            const Spacer(),
            if (desktop)
              for (final (texto, key) in _items(en))
                Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: _Clic(
                    onTap: () => _irA(key),
                    child: Text(texto, style: _letra(size: 13, spacing: 0.6)),
                  ),
                ),
            SizedBox(width: desktop ? 34 : 12),
            _Clic(
              onTap: () => idioma.setLanguage(en ? 'es' : 'en'),
              child: Text.rich(TextSpan(children: [
                TextSpan(
                    text: 'ES',
                    style: _letra(
                        size: 13,
                        color: en ? _C.tintaSuave : _C.tinta,
                        weight: en ? FontWeight.w400 : FontWeight.w700)),
                TextSpan(
                    text: ' / ',
                    style: _letra(size: 13, color: _C.tintaSuave)),
                TextSpan(
                    text: 'EN',
                    style: _letra(
                        size: 13,
                        color: en ? _C.tinta : _C.tintaSuave,
                        weight: en ? FontWeight.w700 : FontWeight.w400)),
              ])),
            ),
            if (!desktop) ...[
              const SizedBox(width: 14),
              IconButton(
                onPressed: () => setState(() => _menuAbierto = !_menuAbierto),
                icon: FaIcon(
                  _menuAbierto ? FontAwesomeIcons.xmark : FontAwesomeIcons.bars,
                  color: _C.tinta,
                  size: 20,
                ),
                tooltip: 'Menú',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _menuCelular(bool en) {
    return Positioned.fill(
      top: 72,
      child: Container(
        color: _C.fondo.withValues(alpha: 0.98),
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (texto, key) in _items(en))
              _Clic(
                onTap: () => _irA(key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(texto, style: _letra(size: 26, spacing: 1)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Portada ─────────────────────────

class _Portada extends StatelessWidget {
  const _Portada({
    required this.deriva,
    required this.desktop,
    required this.en,
    required this.onProyectos,
  });

  final ValueListenable<double> deriva;
  final bool desktop;
  final bool en;
  final VoidCallback onProyectos;

  // Los teléfonos del fondo están en tools/collage_portada.py.

  @override
  Widget build(BuildContext context) {
    final alto = math.max(MediaQuery.of(context).size.height, 620.0);
    return SizedBox(
      height: alto,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: AnimatedBuilder(
              animation: deriva,
              builder: (context, child) => Transform.translate(
                offset: Offset(-60 + 120 * deriva.value, 40 - 80 * deriva.value),
                child: child,
              ),
              // Collage armado como UNA imagen (tools/collage_portada.py):
              // antes se dibujaban 28 teléfonos con sombras en cada cuadro de
              // la animación y calentaba la compu (17/12/2026).
              child: OverflowBox(
                maxWidth: 3400,
                maxHeight: 3400,
                child: Image.asset(
                  'assets/images/collage_portada.jpg',
                  width: 3400,
                  height: 3400,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
          // Oscurecido: arriba deja ver, abajo tapa para que se lea el texto.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC16181F), Color(0xD916181F), Color(0xFA16181F)],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
          Positioned(
            left: desktop ? 100 : 22,
            right: desktop ? 100 : 22,
            bottom: desktop ? 90 : 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Text(
                    en
                        ? 'A small development studio in Rosario, Argentina. We build booking systems, management tools and websites shaped around each business.'
                        : 'Un equipo de desarrollo con base en Rosario, Argentina. Hacemos sistemas de turnos, de gestión y páginas web a la medida de cada negocio.',
                    style: _letra(
                      size: desktop ? 42 : 27,
                      height: 1.3,
                      spacing: -0.4,
                    ),
                  ),
                ),
                SizedBox(height: desktop ? 36 : 28),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    _Capsula(
                      texto: en ? 'SEE PROJECTS' : 'VER PROYECTOS',
                      onTap: onProyectos,
                    ),
                    _Capsula(
                      texto: 'WHATSAPP',
                      icono: FontAwesomeIcons.whatsapp,
                      onTap: () => _abrir(_whatsappUrl),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

// ───────────────────────── Servicios ─────────────────────────

class _Servicios extends StatelessWidget {
  const _Servicios({super.key, required this.desktop, required this.en});
  final bool desktop;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final servicios = [
      (
        FontAwesomeIcons.calendar,
        en ? 'BOOKING SYSTEMS' : 'SISTEMAS DE TURNOS',
        en
            ? 'Online bookings with deposits, WhatsApp reminders and a schedule for restaurants, salons, barbers and tattoo studios.'
            : 'Reservas online con seña, recordatorios por WhatsApp y agenda para restaurantes, salones, barberías y estudios de tatuaje.',
        -0.035,
      ),
      (
        FontAwesomeIcons.windowMaximize,
        en ? 'WEBSITES' : 'PÁGINAS WEB',
        en
            ? 'Websites and portfolios with their own identity: fast, made for phones and ready to share on WhatsApp and Instagram.'
            : 'Webs y portfolios con identidad propia: rápidas, pensadas para el celular y listas para compartir por WhatsApp e Instagram.',
        0.03,
      ),
      (
        FontAwesomeIcons.lightbulb,
        en ? 'CUSTOM SYSTEMS' : 'SISTEMAS A MEDIDA',
        en
            ? 'Management built for your business: cash register, stock, clients and follow-up. We design it with you, from the way you work.'
            : 'Gestión pensada para tu negocio: caja, stock, clientes y seguimiento. Lo armamos con vos, a partir de cómo trabajás.',
        0.025,
      ),
      (
        FontAwesomeIcons.handshake,
        en ? 'ONGOING SUPPORT' : 'ACOMPAÑAMIENTO',
        en
            ? 'Real support: we talk, we adjust and we stay with you after launch. No tickets, no automatic replies.'
            : 'Soporte real: hablamos, ajustamos y te acompañamos después de la entrega. Nada de tickets ni respuestas automáticas.',
        -0.03,
      ),
    ];

    final tarjetas = [
      for (final (icono, titulo, texto, giro) in servicios)
        _ServicioItem(
          icono: icono,
          titulo: titulo,
          texto: texto,
          giro: giro,
          desktop: desktop,
        ),
    ];

    return _Seccion(
      titulo: en ? 'SERVICES' : 'SERVICIOS',
      desktop: desktop,
      child: desktop
          ? Column(
              children: [
                for (var i = 0; i < tarjetas.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 70),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: tarjetas[i]),
                        const SizedBox(width: 60),
                        Expanded(child: tarjetas[i + 1]),
                      ],
                    ),
                  ),
              ],
            )
          : Column(
              children: [
                for (final t in tarjetas)
                  Padding(padding: const EdgeInsets.only(bottom: 56), child: t),
              ],
            ),
    );
  }
}

class _ServicioItem extends StatelessWidget {
  const _ServicioItem({
    required this.icono,
    required this.titulo,
    required this.texto,
    required this.giro,
    required this.desktop,
  });

  final IconData icono;
  final String titulo;
  final String texto;
  final double giro;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FaIcon(icono, size: desktop ? 52 : 44, color: _C.tinta),
        const SizedBox(height: 26),
        Transform.rotate(
          angle: giro,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: desktop ? 30 : 22,
              vertical: desktop ? 10 : 8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: _C.tinta, width: 1.2),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              titulo,
              textAlign: TextAlign.center,
              style: _letra(size: desktop ? 28 : 22, height: 1.1),
            ),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: _letra(size: 15.5, height: 1.6, color: _C.tintaSuave),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Proyectos ─────────────────────────

class _Proyectos extends StatelessWidget {
  const _Proyectos({super.key, required this.ancho, required this.en});
  final double ancho;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final desktop = ancho > 900;
    final columnas = ancho > 1100 ? 3 : (ancho > 640 ? 2 : 1);

    final proyectos = [
      (
        'Reservas JJ',
        en ? 'RESTAURANTS' : 'RESTAURANTES',
        en
            ? 'Bookings with deposit and confirmation for restaurants and bars.'
            : 'Reservas con seña y confirmación para restaurantes y bares.',
        'assets/images/reservas_landing1.jpg',
        'https://reserva-jj.web.app',
      ),
      (
        'Bella Color',
        en ? 'BEAUTY SALONS' : 'SALONES DE BELLEZA',
        en
            ? 'Bookings, cash register, stock and client records for salons.'
            : 'Turnos, caja, stock y fichas de clientas para salones.',
        'assets/images/bellacolor_promo_new.jpg',
        'https://bella-color.web.app',
      ),
      (
        'Juke-Box',
        en ? 'BARBERS' : 'BARBEROS Y LADY BARBER',
        en
            ? 'Bookings for barbers and lady barbers, with their own look.'
            : 'Turnos para barberos y lady barber, con estética propia.',
        'assets/images/jukebox_landing1.jpg',
        'https://juke-box-reserva.web.app',
      ),
      (
        'Tattoo Reservas',
        en ? 'TATTOO STUDIOS' : 'ESTUDIOS DE TATUAJE',
        en
            ? 'Bookings and deposits for tattoo studios. The design is still yours.'
            : 'Turnos y señas para estudios de tatuaje. El diseño lo sigue hablando el artista.',
        'assets/images/tattoo_landing1.jpg',
        'https://tatoo-reservas.web.app',
      ),
      (
        'Ciabatta',
        en ? 'BAKERY' : 'PANADERÍA',
        en
            ? 'Online orders for an artisan bakery: for home, events and businesses, with a panel for the staff.'
            : 'Pedidos online para una panadería artesanal: para casa, eventos y negocios, con panel para el personal.',
        'assets/images/ciabatta_web.jpg',
        'https://ciabatta-panaderia.web.app/',
      ),
      (
        'Sodita',
        en ? 'BAR' : 'BAR',
        en
            ? 'Website for a bar: menu, event lineup, online shop and its own admin panel.'
            : 'Web para un bar: carta, programación de eventos, tienda online y panel propio.',
        'assets/images/sodita_home_tel.jpg',
        'https://soditaweb.web.app/',
      ),
      (
        'Luján Allemand',
        en ? 'ARTIST PORTFOLIO' : 'PORTFOLIO DE ARTISTA',
        en ? 'Gallery for a visual artist.' : 'Galería de obra para una artista plástica.',
        'assets/images/lujan.jpg',
        'https://lujan-allemand.web.app',
      ),
      (
        'Emiliana Arias',
        en ? 'MUSICIAN PORTFOLIO' : 'PORTFOLIO DE MÚSICA',
        en
            ? 'Portfolio for a percussionist: performances, instrument making and music projects.'
            : 'Portfolio de percusionista: performances, luthería y proyectos musicales.',
        'assets/images/emiliana.jpg',
        'https://emiarias-8d598.web.app/',
      ),
      (
        'MicroSynth',
        en ? 'WEB SYNTHESIZER' : 'SINTETIZADOR WEB',
        en
            ? 'A synthesizer that plays in the browser, tuned to 432 Hz. ADSR + L envelope (attack, decay, sustain, release and note length), LFO and a 16-step sequencer. Play it with the keyboard or the pads.'
            : 'Un sintetizador que suena en el navegador, afinado en 432 Hz. Envolvente ADSR + L (ataque, decaimiento, sostenido, liberación y largo de nota), LFO y secuenciador de 16 pasos. Se toca con el teclado o con los pads.',
        'assets/images/microsynth_web.jpg',
        'https://musica-25fe3.web.app/',
      ),
      (
        'Biblioteca María Elena Walsh',
        en ? 'LIBRARY · IRELAND' : 'BIBLIOTECA · IRLANDA',
        en
            ? 'An Argentine library in Ireland: catalogue, loans and membership, in Spanish and English.'
            : 'Una biblioteca argentina en Irlanda: catálogo, préstamos y socios, en español e inglés.',
        'assets/images/biblio_web.jpg',
        'https://bibliowalsh.org/',
      ),
      (
        'Kraken',
        en ? 'TECH REPAIRS' : 'SERVICIO TÉCNICO',
        en ? 'Website for a repair shop.' : 'Web para un servicio técnico.',
        'assets/images/kraken_tel.jpg',
        'https://krakenreparaciones.com/',
      ),
    ];

    final tarjetas = [
      for (final (nombre, rubro, texto, imagen, url) in proyectos)
        _ProyectoTarjeta(
          nombre: nombre,
          rubro: rubro,
          texto: texto,
          imagen: imagen,
          url: url,
          altoImagen: desktop ? 360 : 320,
          verTexto: en ? 'VIEW LIVE' : 'VER EN VIVO',
        ),
    ];

    return _Seccion(
      titulo: en ? 'PROJECTS' : 'PROYECTOS',
      desktop: desktop,
      child: LayoutBuilder(builder: (context, c) {
        const sep = 34.0;
        final w = (c.maxWidth - sep * (columnas - 1)) / columnas;
        return Wrap(
          spacing: sep,
          runSpacing: 56,
          children: [for (final t in tarjetas) SizedBox(width: w, child: t)],
        );
      }),
    );
  }
}

class _ProyectoTarjeta extends StatefulWidget {
  const _ProyectoTarjeta({
    required this.nombre,
    required this.rubro,
    required this.texto,
    required this.imagen,
    required this.url,
    required this.altoImagen,
    required this.verTexto,
  });

  final String nombre;
  final String rubro;
  final String texto;
  final String imagen;
  final String url;
  final double altoImagen;
  final String verTexto;

  @override
  State<_ProyectoTarjeta> createState() => _ProyectoTarjetaState();
}

class _ProyectoTarjetaState extends State<_ProyectoTarjeta> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: GestureDetector(
        onTap: () => _abrir(widget.url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: widget.altoImagen,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _C.fondoAlto,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _encima ? _C.tinta : _C.linea),
              ),
              clipBehavior: Clip.antiAlias,
              child: AnimatedScale(
                scale: _encima ? 1.04 : 1,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                child: Image.asset(
                  widget.imagen,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(widget.nombre, style: _letra(size: 24, spacing: -0.3)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: _C.linea),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(widget.rubro,
                  style: _letra(size: 11, spacing: 1.6, color: _C.tintaSuave)),
            ),
            const SizedBox(height: 12),
            Text(widget.texto,
                style: _letra(size: 15, height: 1.55, color: _C.tintaSuave)),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(widget.verTexto,
                    style: _letra(
                        size: 12,
                        spacing: 2.5,
                        weight: FontWeight.w500,
                        color: _encima ? _C.tinta : _C.tintaSuave)),
                const SizedBox(width: 8),
                AnimatedSlide(
                  offset: Offset(_encima ? 0.4 : 0, 0),
                  duration: const Duration(milliseconds: 250),
                  child: FaIcon(FontAwesomeIcons.arrowRight,
                      size: 11, color: _encima ? _C.tinta : _C.tintaSuave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Quiénes somos ─────────────────────────

class _Nosotros extends StatelessWidget {
  const _Nosotros({super.key, required this.desktop, required this.en});
  final bool desktop;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final base = _letra(size: 16, height: 1.75, color: _C.tintaSuave);
    final fuerte = _letra(size: 16, height: 1.75, weight: FontWeight.w700);

    final texto = Text.rich(
      TextSpan(style: base, children: en
          ? [
              TextSpan(text: 'Programación JJ', style: fuerte),
              const TextSpan(
                  text: ' was born from friendship and the spirit of cooperativism, based in Rosario, Argentina. We are freelance developers specialized in '),
              TextSpan(text: 'management systems for real businesses', style: fuerte),
              const TextSpan(
                  text: '. No generic software: we listen to each client and build solutions that actually work.\n\nWe offer real, reachable support. Not a ticket in a form: we talk, we understand how you work and we walk the road with you.'),
            ]
          : [
              TextSpan(text: 'Programación JJ', style: fuerte),
              const TextSpan(
                  text: ' nace de la amistad y del espíritu del cooperativismo, con base en Rosario, Argentina. Somos freelancers especializados en '),
              TextSpan(text: 'sistemas de gestión para negocios reales', style: fuerte),
              const TextSpan(
                  text: '. No hacemos software genérico: escuchamos a cada cliente y desarrollamos soluciones que realmente funcionan.\n\nTe ofrecemos soporte real y accesible. No es un ticket en un formulario: hablamos, entendemos tus procesos y te acompañamos en el camino.'),
            ]),
    );

    final capsulas = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Capsula(
          texto: 'INSTAGRAM',
          icono: FontAwesomeIcons.instagram,
          giro: 0.025,
          ancho: 230,
          onTap: () => _abrir(_instagramUrl),
        ),
        const SizedBox(height: 14),
        _Capsula(
          texto: 'WHATSAPP',
          icono: FontAwesomeIcons.whatsapp,
          giro: -0.03,
          ancho: 230,
          onTap: () => _abrir(_whatsappUrl),
        ),
        const SizedBox(height: 14),
        _Capsula(
          texto: 'EMAIL',
          icono: FontAwesomeIcons.envelope,
          giro: 0.02,
          ancho: 230,
          onTap: () => _abrir(_mailUrl),
        ),
      ],
    );

    final foto = ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: desktop ? 460 : 380,
        width: double.infinity,
        child: Image.asset(
          'assets/images/team_working.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );

    return _Seccion(
      titulo: en ? 'ABOUT US' : 'QUIÉNES SOMOS',
      desktop: desktop,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [texto, const SizedBox(height: 50), capsulas],
                  ),
                ),
                const SizedBox(width: 80),
                Expanded(flex: 4, child: foto),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                texto,
                const SizedBox(height: 40),
                foto,
                const SizedBox(height: 40),
                capsulas,
              ],
            ),
    );
  }
}

// ───────────────────────── Contacto ─────────────────────────

class _Contacto extends StatelessWidget {
  const _Contacto({super.key, required this.desktop, required this.en});
  final bool desktop;
  final bool en;

  @override
  Widget build(BuildContext context) {
    Widget icono(IconData i, String url, String nombre) => Padding(
          padding: const EdgeInsets.only(right: 32),
          child: Tooltip(
            message: nombre,
            child: _Clic(
              onTap: () => _abrir(url),
              child: FaIcon(i, size: desktop ? 36 : 32, color: _C.tinta),
            ),
          ),
        );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          desktop ? 100 : 22, desktop ? 60 : 30, desktop ? 100 : 22, desktop ? 120 : 80),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                en
                    ? 'Got a business to organize?\nLet\'s talk!'
                    : '¿Tenés un negocio para organizar?\n¡Hablemos!',
                style: _letra(size: desktop ? 52 : 34, height: 1.15, spacing: -0.8),
              ),
              SizedBox(height: desktop ? 60 : 44),
              Row(
                children: [
                  icono(FontAwesomeIcons.whatsapp, _whatsappUrl, 'WhatsApp'),
                  icono(FontAwesomeIcons.instagram, _instagramUrl, 'Instagram'),
                  icono(FontAwesomeIcons.envelope, _mailUrl, 'Email'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pie extends StatelessWidget {
  const _Pie({required this.en});
  final bool en;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 22),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _C.linea)),
      ),
      child: Text(
        '© 2026 Programación JJ · Rosario, Argentina',
        textAlign: TextAlign.center,
        style: _letra(size: 12.5, spacing: 0.5, color: _C.tintaSuave),
      ),
    );
  }
}

// ───────────────────────── Piezas comunes ─────────────────────────

class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.titulo,
    required this.desktop,
    required this.child,
  });

  final String titulo;
  final bool desktop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: desktop ? 100 : 22,
        vertical: desktop ? 70 : 50,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: _letra(size: desktop ? 22 : 19, spacing: 2.2)),
              SizedBox(height: desktop ? 90 : 56),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón en cápsula de borde fino, como los de la referencia.
class _Capsula extends StatefulWidget {
  const _Capsula({
    required this.texto,
    required this.onTap,
    this.icono,
    this.giro = 0,
    this.ancho,
  });

  final String texto;
  final VoidCallback onTap;
  final IconData? icono;
  final double giro;
  final double? ancho;

  @override
  State<_Capsula> createState() => _CapsulaState();
}

class _CapsulaState extends State<_Capsula> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final color = _encima ? _C.fondo : _C.tinta;
    return Transform.rotate(
      angle: widget.giro,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _encima = true),
        onExit: (_) => setState(() => _encima = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.ancho,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            decoration: BoxDecoration(
              color: _encima ? _C.tinta : Colors.transparent,
              border: Border.all(color: _C.tinta, width: 1),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icono != null) ...[
                  FaIcon(widget.icono, size: 14, color: color),
                  const SizedBox(width: 12),
                ],
                Text(widget.texto,
                    style: _letra(size: 13.5, spacing: 3.5, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Clic extends StatelessWidget {
  const _Clic({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: child),
      );
}
