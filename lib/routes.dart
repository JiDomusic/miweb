import 'package:flutter/material.dart';
import 'package:miweb/proyectos_page.dart';
import 'contacto_page.dart';
import 'home_page.dart';
import 'home_estudio_page.dart';


final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeEstudioPage(),
  // Portada anterior (antes del rediseño de nov 2026), de respaldo.
  '/anterior': (context) => const HomePage(),
  '/proyectos': (context) => const ProyectosPage(),
  '/contacto': (context) => const ContactoPage(),
};
