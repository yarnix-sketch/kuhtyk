/// Hand-made cartoon mini-illustrations: dishes, ingredients, cooking steps.
/// Thick dark outlines and bright fills, matching the Кухтик logo.
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

const _o = 'stroke="#2B211B" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"';
const _o2 = 'stroke="#2B211B" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"';

String _svg48(String body) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">$body</svg>';
String _svg24(String body) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">$body</svg>';

/// Background tint behind each dish illustration.
const Map<String, Color> dishTints = {
  'pot': Color(0xFFFFE066),
  'dumpling': Color(0xFFFFE066),
  'skewer': Color(0xFFFFC2D4),
  'soup': Color(0xFFB9F0CF),
  'salad': Color(0xFFB9F0CF),
  'cake': Color(0xFFFFC2D4),
  'pancake': Color(0xFFFFE066),
  'pizza': Color(0xFFFFD3B8),
  'bread': Color(0xFFFFD3B8),
  'pasta': Color(0xFFFFE066),
  'rice': Color(0xFFD9ECFF),
  'fish': Color(0xFFD9ECFF),
  'chicken': Color(0xFFFFD3B8),
  'egg': Color(0xFFFFE066),
  'drink': Color(0xFFD9ECFF),
  'jar': Color(0xFFFFC2D4),
  'meat': Color(0xFFFFC2D4),
  'snack': Color(0xFFB9F0CF),
};

const Map<String, String> dishLabels = {
  'pot': 'Каструлька',
  'dumpling': 'Хінкалі й вареники',
  'skewer': 'Шашлик',
  'soup': 'Суп',
  'salad': 'Салат',
  'cake': 'Торт',
  'pancake': 'Млинці',
  'pizza': 'Піца',
  'bread': 'Випічка',
  'pasta': 'Паста',
  'rice': 'Рис і плов',
  'fish': 'Риба',
  'chicken': 'Курка',
  'egg': 'Яйця',
  'drink': 'Напій',
  'jar': 'Соус і заготовки',
  'meat': 'М\'ясо',
  'snack': 'Закуска',
};

final Map<String, String> _dish = {
  'pot': _svg48('''
<path d="M18 13 q-3-3 0-6 M30 13 q3-3 0-6" fill="none" stroke="#FFC400" stroke-width="2.5" stroke-linecap="round"/>
<rect x="7" y="17" width="34" height="6" rx="3" fill="#FF5A1F" $_o/>
<path d="M10 23 h28 v10 a8 8 0 0 1-8 8 h-12 a8 8 0 0 1-8-8z" fill="#FF5A1F" $_o/>
<path d="M10 27 h-4 M38 27 h4" $_o/>
<circle cx="19" cy="31" r="1.6" fill="#2B211B"/><circle cx="29" cy="31" r="1.6" fill="#2B211B"/>
<path d="M21 35 q3 3 6 0" fill="none" $_o2/>'''),
  'dumpling': _svg48('''
<path d="M7 36 C7 24 17 18 24 10 C31 18 41 24 41 36 Z" fill="#FFF4DC" $_o/>
<path d="M24 10 v-4 M17 22 l7-12 l7 12 M12 29 l12-19 l12 19" fill="none" $_o2/>
<path d="M5 38 h38" $_o/>
<ellipse cx="17" cy="31" rx="2.4" ry="1.5" fill="#FF8FB1"/><ellipse cx="31" cy="31" rx="2.4" ry="1.5" fill="#FF8FB1"/>
<circle cx="20.5" cy="28" r="1.4" fill="#2B211B"/><circle cx="27.5" cy="28" r="1.4" fill="#2B211B"/>'''),
  'skewer': _svg48('''
<path d="M6 42 L42 6" stroke="#5C4A3D" stroke-width="3" stroke-linecap="round"/>
<rect x="10" y="26" width="11" height="11" rx="3" transform="rotate(-45 15.5 31.5)" fill="#FF5A1F" $_o/>
<rect x="18.5" y="17.5" width="11" height="11" rx="3" transform="rotate(-45 24 23)" fill="#1DB954" $_o/>
<rect x="27" y="9" width="11" height="11" rx="3" transform="rotate(-45 32.5 14.5)" fill="#FF5A1F" $_o/>
<path d="M30 40 q-2-3 0-6 M37 37 q-2-3 0-6" fill="none" stroke="#FFC400" stroke-width="2.5" stroke-linecap="round"/>'''),
  'soup': _svg48('''
<path d="M18 13 q-2-3 0-6 M28 13 q2-3 0-6" fill="none" stroke="#FFC400" stroke-width="2.5" stroke-linecap="round"/>
<path d="M5 21 h38 v4 a15 15 0 0 1-15 15 h-8 a15 15 0 0 1-15-15z" fill="#FFF4DC" $_o/>
<path d="M8 21 c3-5 8-5 10-1 c2-5 10-5 12 0 c2-4 7-3 9 1" fill="#FF5A1F" $_o2/>
<path d="M33 9 l7 12" $_o/>
<path d="M14 42 h20" $_o/>'''),
  'salad': _svg48('''
<path d="M10 22 c-2-8 6-12 10-6 c2-8 12-8 12 0 c5-5 12 0 8 6" fill="#1DB954" $_o/>
<circle cx="18" cy="19" r="3.5" fill="#FF5A1F" $_o2/>
<circle cx="30" cy="18" r="3" fill="#FFC400" $_o2/>
<path d="M5 22 h38 a19 17 0 0 1-38 0z" fill="#FFF4DC" $_o/>
<path d="M17 30 q7 5 14 0" fill="none" $_o2/>'''),
  'cake': _svg48('''
<path d="M24 6 v5" $_o/><path d="M24 4 q2 1.5 0 3 q-2-1.5 0-3z" fill="#FFC400" $_o2/>
<rect x="9" y="20" width="30" height="20" rx="3" fill="#FFF4DC" $_o/>
<path d="M9 26 c4 4 6-2 10 2 c4 4 6-2 10 2 c4 4 6-2 10 0 v-7 a3 3 0 0 0-3-3 h-24 a3 3 0 0 0-3 3z" fill="#FF8FB1" $_o/>
<rect x="20" y="11" width="8" height="9" rx="2" fill="#FF5A1F" $_o2/>
<path d="M6 40 h36" $_o/>
<circle cx="17" cy="34" r="1.4" fill="#2B211B"/><circle cx="31" cy="34" r="1.4" fill="#2B211B"/>'''),
  'pancake': _svg48('''
<ellipse cx="24" cy="36" rx="19" ry="6" fill="#FFF4DC" $_o/>
<ellipse cx="24" cy="31" rx="16" ry="5" fill="#FFC400" $_o/>
<ellipse cx="24" cy="26" rx="16" ry="5" fill="#FFC400" $_o/>
<ellipse cx="24" cy="21" rx="16" ry="5" fill="#FFC400" $_o/>
<path d="M18 19 q6 4 12 0 q-1 6-6 6 q-5 0-6-6z" fill="#D63A17" $_o2/>
<rect x="20" y="11" width="8" height="7" rx="1.5" fill="#FFF4DC" $_o2/>'''),
  'pizza': _svg48('''
<path d="M24 42 L6 12 a28 18 0 0 1 36 0z" fill="#FFC400" $_o/>
<path d="M6 12 a28 18 0 0 1 36 0 l-2.5 4 a24 14 0 0 0-31 0z" fill="#E8A060" $_o2/>
<circle cx="19" cy="22" r="3" fill="#D63A17" $_o2/><circle cx="29" cy="24" r="3" fill="#D63A17" $_o2/>
<circle cx="24" cy="32" r="2.5" fill="#D63A17" $_o2/>
<path d="M27 17 l2 2 M16 28 l2-1" stroke="#1DB954" stroke-width="2.5" stroke-linecap="round"/>'''),
  'bread': _svg48('''
<path d="M7 26 c0-10 8-14 17-14 s17 4 17 14 v10 a4 4 0 0 1-4 4 h-26 a4 4 0 0 1-4-4z" fill="#E8A060" $_o/>
<path d="M15 20 l4 5 M23 18 l4 5 M31 20 l4 5" $_o2/>
<ellipse cx="16" cy="32" rx="2.4" ry="1.5" fill="#FF8FB1"/><ellipse cx="32" cy="32" rx="2.4" ry="1.5" fill="#FF8FB1"/>
<circle cx="20" cy="30" r="1.4" fill="#2B211B"/><circle cx="28" cy="30" r="1.4" fill="#2B211B"/>
<path d="M22 34 q2 2 4 0" fill="none" $_o2/>'''),
  'pasta': _svg48('''
<path d="M5 26 h38 a19 15 0 0 1-38 0z" fill="#FFF4DC" $_o/>
<path d="M11 26 c0-8 6-6 7-2 c1-8 8-8 9-2 c1-6 8-6 9 0 c1-3 3-3 3 4" fill="#FFC400" $_o/>
<path d="M16 22 q4-4 8 0 q4 4 8 0" fill="none" $_o2/>
<circle cx="24" cy="20" r="3" fill="#D63A17" $_o2/>
<path d="M33 6 l-6 16 M38 7 l-8 15" $_o/>'''),
  'rice': _svg48('''
<path d="M10 25 c0-9 6-13 14-13 s14 4 14 13" fill="#FFFFFF" $_o/>
<path d="M17 18 l2 1 M24 15 l1 2 M30 19 l2-1 M20 22 l1 1 M28 23 l1-1" $_o2/>
<path d="M5 25 h38 a19 15 0 0 1-38 0z" fill="#FF5A1F" $_o/>
<path d="M15 32 h18" stroke="#FFC400" stroke-width="3" stroke-linecap="round"/>'''),
  'fish': _svg48('''
<path d="M6 24 c6-10 22-12 30 0 c-8 12-24 10-30 0z" fill="#9DD3F5" $_o/>
<path d="M36 24 l7-7 v14z" fill="#9DD3F5" $_o/>
<circle cx="15" cy="22" r="2" fill="#2B211B"/>
<path d="M22 18 q3 6 0 12 M27 18 q3 6 0 12" fill="none" $_o2/>
<ellipse cx="15" cy="27" rx="2" ry="1.2" fill="#FF8FB1"/>'''),
  'chicken': _svg48('''
<path d="M30 8 c8 0 12 8 8 15 c-3 5-9 6-12 5 l-9 9" fill="#E8A060" $_o/>
<path d="M30 8 c8 0 12 8 8 15 c-3 5-9 6-12 5 c-4-1-6-6-5-10 c1-6 5-10 9-10z" fill="#E8A060" $_o/>
<path d="M18 30 l-8 8" stroke="#FFF4DC" stroke-width="6" stroke-linecap="round"/>
<path d="M18 30 l-8 8" fill="none" $_o2/>
<circle cx="9" cy="40" r="3.5" fill="#FFF4DC" $_o2/><circle cx="7" cy="36" r="3" fill="#FFF4DC" $_o2/>
<path d="M27 14 q4-2 7 1" fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round"/>'''),
  'egg': _svg48('''
<ellipse cx="24" cy="28" rx="18" ry="13" fill="#FFFFFF" $_o/>
<circle cx="24" cy="27" r="7" fill="#FFC400" $_o/>
<circle cx="22" cy="25" r="1.5" fill="#FFFFFF"/>
<path d="M12 40 h24" $_o/>'''),
  'drink': _svg48('''
<path d="M12 12 h24 l-3 28 a3 3 0 0 1-3 2.5 h-12 a3 3 0 0 1-3-2.5z" fill="#D9ECFF" $_o/>
<path d="M13.5 22 h21 l-2 17 a2 2 0 0 1-2 2 h-13 a2 2 0 0 1-2-2z" fill="#FF8FB1"/>
<path d="M12 12 h24 l-3 28 a3 3 0 0 1-3 2.5 h-12 a3 3 0 0 1-3-2.5z" fill="none" $_o/>
<path d="M27 4 l-3 22" $_o/>
<circle cx="35" cy="13" r="5" fill="#FFC400" $_o2/>
<circle cx="19" cy="30" r="2" fill="#FFFFFF" opacity=".8"/><circle cx="26" cy="34" r="1.5" fill="#FFFFFF" opacity=".8"/>'''),
  'jar': _svg48('''
<rect x="14" y="6" width="20" height="7" rx="2" fill="#FF5A1F" $_o/>
<path d="M12 16 a3 3 0 0 1 3-3 h18 a3 3 0 0 1 3 3 v22 a4 4 0 0 1-4 4 h-16 a4 4 0 0 1-4-4z" fill="#D63A17" $_o/>
<rect x="15" y="22" width="18" height="11" rx="2" fill="#FFF4DC" $_o2/>
<circle cx="21" cy="27" r="1.3" fill="#2B211B"/><circle cx="27" cy="27" r="1.3" fill="#2B211B"/>
<path d="M22 30 q2 1.5 4 0" fill="none" $_o2/>
<path d="M16 17 v3" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" opacity=".7"/>'''),
  'meat': _svg48('''
<path d="M10 20 c2-10 18-14 26-6 c7 7 4 20-6 23 c-8 3-14 0-17-4 c-3-4-4-8-3-13z" fill="#FF5A1F" $_o/>
<path d="M15 21 c2-6 12-9 17-4 c4 4 2 12-4 14 c-6 2-12-2-13-10z" fill="#FF8FB1" $_o2/>
<circle cx="26" cy="24" r="3.5" fill="#FFF4DC" $_o2/>
<path d="M33 37 l6 6" stroke="#FFF4DC" stroke-width="5" stroke-linecap="round"/>
<path d="M33 37 l6 6" fill="none" $_o2/>'''),
  'snack': _svg48('''
<rect x="6" y="26" width="36" height="10" rx="4" fill="#E8A060" $_o/>
<path d="M8 26 c2-6 8-8 12-4 c3-5 11-5 14 0 c3-3 7-2 7 4" fill="#1DB954" $_o/>
<circle cx="17" cy="21" r="3.5" fill="#FF5A1F" $_o2/><circle cx="30" cy="20" r="3.5" fill="#FFC400" $_o2/>
<path d="M24 8 v14" $_o/><circle cx="24" cy="7" r="2" fill="#D63A17" $_o2/>
<path d="M6 40 h36" $_o/>'''),
};

final Map<String, String> _ingredient = {
  'flour': _svg24('<path d="M6 7 h12 l1 13 a1 1 0 0 1-1 1 h-12 a1 1 0 0 1-1-1z" fill="#FFF4DC" $_o2/><path d="M8 7 l1-3 h6 l1 3" fill="#FFF4DC" $_o2/><path d="M12 11 v6 M10 13 l2 1 M14 13 l-2 1 M10 15.5 l2 1 M14 15.5 l-2 1" stroke="#E8A060" stroke-width="1.5" stroke-linecap="round"/>'),
  'sugar': _svg24('<rect x="4" y="9" width="9" height="9" rx="1.5" fill="#FFFFFF" $_o2/><rect x="11" y="5" width="9" height="9" rx="1.5" fill="#FFFFFF" $_o2/><circle cx="17" cy="18" r="1.3" fill="#FFC400"/>'),
  'salt': _svg24('<path d="M8 9 h8 v10 a2 2 0 0 1-2 2 h-4 a2 2 0 0 1-2-2z" fill="#FFFFFF" $_o2/><path d="M8 9 a4 5 0 0 1 8 0z" fill="#9DD3F5" $_o2/><circle cx="11" cy="6" r=".9" fill="#2B211B"/><circle cx="13" cy="5.5" r=".9" fill="#2B211B"/>'),
  'spice': _svg24('<path d="M9 8 c-4 3-5 9-1 13 c3-2 6-6 6-11" fill="#D63A17" $_o2/><path d="M10 8 q1-4 5-5" fill="none" stroke="#1DB954" stroke-width="2" stroke-linecap="round"/><circle cx="17" cy="14" r="1.2" fill="#2B211B"/><circle cx="19" cy="18" r="1.2" fill="#2B211B"/><circle cx="16" cy="20" r="1.2" fill="#2B211B"/>'),
  'herb': _svg24('<path d="M12 21 v-12" $_o2/><path d="M12 13 c-6 0-7-5-6-8 c4 0 6 3 6 8z M12 11 c5 0 7-4 6-7 c-4 0-6 3-6 7z" fill="#1DB954" $_o2/>'),
  'egg': _svg24('<path d="M12 3 c4 0 7 6 7 11 a7 7 0 0 1-14 0 c0-5 3-11 7-11z" fill="#FFF4DC" $_o2/><path d="M9 9 q1-2 2-3" fill="none" stroke="#FFFFFF" stroke-width="1.5" stroke-linecap="round"/>'),
  'dairy': _svg24('<path d="M8 3 h8 v3 l2 3 v11 a1 1 0 0 1-1 1 h-10 a1 1 0 0 1-1-1 v-11 l2-3z" fill="#FFFFFF" $_o2/><path d="M6 12 h12 v5 h-12z" fill="#9DD3F5"/><path d="M8 3 h8 v3 l2 3 v11 a1 1 0 0 1-1 1 h-10 a1 1 0 0 1-1-1 v-11 l2-3z" fill="none" $_o2/>'),
  'oil': _svg24('<path d="M10 3 h4 v4 l3 4 v9 a1 1 0 0 1-1 1 h-8 a1 1 0 0 1-1-1 v-9 l3-4z" fill="#FFC400" $_o2/><path d="M9 14 h6" stroke="#FFFFFF" stroke-width="1.5" stroke-linecap="round"/>'),
  'meat': _svg24('<path d="M5 10 c1-5 9-7 13-3 c3 3 2 10-3 11 c-4 1-7 0-8-2 c-2-2-2-4-2-6z" fill="#FF5A1F" $_o2/><circle cx="13" cy="12" r="2" fill="#FFF4DC" $_o2/>'),
  'fish': _svg24('<path d="M3 12 c3-5 11-6 15 0 c-4 6-12 5-15 0z" fill="#9DD3F5" $_o2/><path d="M18 12 l3-3 v6z" fill="#9DD3F5" $_o2/><circle cx="7.5" cy="11" r="1" fill="#2B211B"/>'),
  'water': _svg24('<path d="M12 3 c3 5 6 8 6 12 a6 6 0 0 1-12 0 c0-4 3-7 6-12z" fill="#9DD3F5" $_o2/><path d="M9 15 a3 3 0 0 0 2 3" fill="none" stroke="#FFFFFF" stroke-width="1.5" stroke-linecap="round"/>'),
  'grain': _svg24('<path d="M3 12 h18 a9 7 0 0 1-18 0z" fill="#E8A060" $_o2/><circle cx="8" cy="10" r="1.5" fill="#FFF4DC" $_o2/><circle cx="12" cy="9" r="1.5" fill="#FFF4DC" $_o2/><circle cx="16" cy="10" r="1.5" fill="#FFF4DC" $_o2/>'),
  'onion': _svg24('<path d="M12 4 c-1 3-7 6-7 11 a7 6 0 0 0 14 0 c0-5-6-8-7-11z" fill="#FF8FB1" $_o2/><path d="M12 8 c-1 2-3 4-3 7 M12 8 c1 2 3 4 3 7" fill="none" $_o2/><path d="M12 4 v-2" $_o2/>'),
  'fruit': _svg24('<path d="M12 7 c-4-3-9 0-8 6 c1 6 5 9 8 7 c3 2 7-1 8-7 c1-6-4-9-8-6z" fill="#FF5A1F" $_o2/><path d="M12 7 q0-3 2-4" fill="none" $_o2/><path d="M13 5 q3-2 5 0 q-3 2-5 0z" fill="#1DB954" $_o2/>'),
  'nut': _svg24('<path d="M12 3 c5 0 7 5 7 9 c0 5-3 9-7 9 s-7-4-7-9 c0-4 2-9 7-9z" fill="#E8A060" $_o2/><path d="M12 5 v14" stroke="#2B211B" stroke-width="1.5" stroke-linecap="round"/>'),
  'veg': _svg24('<path d="M8 9 l8 0 l-3 12 a1 1 0 0 1-2 0z" fill="#FF5A1F" $_o2/><path d="M12 9 c-2-3-5-4-6-3 M12 9 c0-3 0-5 0-6 M12 9 c2-3 5-4 6-3" fill="none" stroke="#1DB954" stroke-width="2" stroke-linecap="round"/><path d="M10.5 13 h2 M11 16 h1.5" stroke="#2B211B" stroke-width="1.3" stroke-linecap="round"/>'),
};

final Map<String, String> _step = {
  'oven': _svg24('<rect x="3" y="4" width="18" height="16" rx="2" fill="#FFFFFF" $_o2/><rect x="6" y="10" width="12" height="7" rx="1" fill="#FFC400" $_o2/><circle cx="7" cy="7" r=".9" fill="#2B211B"/><circle cx="10" cy="7" r=".9" fill="#2B211B"/>'),
  'grill': _svg24('<path d="M4 9 h16 a8 7 0 0 1-16 0z" fill="#2B211B" $_o2/><path d="M8 16 l-2 5 M16 16 l2 5" $_o2/><path d="M9 6 q-1-2 0-4 M15 6 q-1-2 0-4" fill="none" stroke="#FF5A1F" stroke-width="2" stroke-linecap="round"/>'),
  'pan': _svg24('<ellipse cx="10" cy="13" rx="8" ry="5" fill="#5C4A3D" $_o2/><path d="M17 12 l5-3" stroke="#2B211B" stroke-width="3" stroke-linecap="round"/><circle cx="10" cy="12.5" r="2.5" fill="#FFC400"/>'),
  'pot': _svg24('<rect x="3" y="8" width="18" height="3" rx="1.5" fill="#FF5A1F" $_o2/><path d="M5 11 h14 v6 a3 3 0 0 1-3 3 h-8 a3 3 0 0 1-3-3z" fill="#FF5A1F" $_o2/><path d="M9 6 q-1-2 0-3 M15 6 q-1-2 0-3" fill="none" stroke="#FFC400" stroke-width="2" stroke-linecap="round"/>'),
  'knife': _svg24('<path d="M3 17 L15 5 c2 2 2 5 0 7 l-7 7z" fill="#FFFFFF" $_o2/><path d="M14 13 l6 6" stroke="#5C4A3D" stroke-width="3.5" stroke-linecap="round"/>'),
  'dough': _svg24('<rect x="5" y="9" width="14" height="6" rx="3" fill="#E8A060" $_o2/><path d="M2 12 h3 M19 12 h3" stroke="#2B211B" stroke-width="2.5" stroke-linecap="round"/><path d="M4 20 h16" stroke="#FFC400" stroke-width="2.5" stroke-linecap="round"/>'),
  'bowl': _svg24('<path d="M3 11 h18 a9 8 0 0 1-18 0z" fill="#9DD3F5" $_o2/><path d="M14 10 l5-7" $_o2/><path d="M15 3 c2-1 4 1 4 3 l-3 4z" fill="#FFFFFF" $_o2/>'),
  'timer': _svg24('<circle cx="12" cy="13" r="8" fill="#FFFFFF" $_o2/><path d="M12 13 v-4 M12 13 l3 2" $_o2/><path d="M10 3 h4" $_o2/>'),
  'plate': _svg24('<ellipse cx="12" cy="15" rx="10" ry="5" fill="#FFFFFF" $_o2/><path d="M7 14 c0-4 10-4 10 0" fill="#FF5A1F" $_o2/>'),
  'spoon': _svg24('<ellipse cx="9" cy="8" rx="4" ry="5" transform="rotate(-40 9 8)" fill="#FFC400" $_o2/><path d="M12 11 l8 9" stroke="#2B211B" stroke-width="2.5" stroke-linecap="round"/>'),
};

/// The Кухтик logo: a smiling saucepan with big eyes.
const String logoSvg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
<path d="M48 30 q-6 -6 0 -12 q6 -6 0 -12" fill="none" stroke="#FFC400" stroke-width="6" stroke-linecap="round"/>
<path d="M72 30 q6 -6 0 -12 q-6 -6 0 -12" fill="none" stroke="#FFC400" stroke-width="6" stroke-linecap="round"/>
<path d="M16 64 h12 v14 h-12 a7 7 0 0 1 0 -14z" fill="#FF5A1F" stroke="#2B211B" stroke-width="4" stroke-linejoin="round"/>
<path d="M104 64 h-12 v14 h12 a7 7 0 0 0 0 -14z" fill="#FF5A1F" stroke="#2B211B" stroke-width="4" stroke-linejoin="round"/>
<path d="M26 56 h68 v28 a20 20 0 0 1 -20 20 H46 a20 20 0 0 1 -20 -20z" fill="#FF5A1F" stroke="#2B211B" stroke-width="4" stroke-linejoin="round"/>
<path d="M33 64 v10" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" opacity=".8"/>
<circle cx="60" cy="38" r="7" fill="#FF5A1F" stroke="#2B211B" stroke-width="4"/>
<rect x="20" y="44" width="80" height="13" rx="6.5" fill="#FF5A1F" stroke="#2B211B" stroke-width="4"/>
<ellipse cx="47" cy="74" rx="7" ry="8.5" fill="#FFFFFF" stroke="#2B211B" stroke-width="3"/>
<ellipse cx="73" cy="74" rx="7" ry="8.5" fill="#FFFFFF" stroke="#2B211B" stroke-width="3"/>
<circle cx="48.5" cy="76" r="4" fill="#2B211B"/><circle cx="74.5" cy="76" r="4" fill="#2B211B"/>
<circle cx="50" cy="74.5" r="1.4" fill="#FFFFFF"/><circle cx="76" cy="74.5" r="1.4" fill="#FFFFFF"/>
<ellipse cx="36" cy="88" rx="6" ry="4" fill="#FF8FB1"/><ellipse cx="84" cy="88" rx="6" ry="4" fill="#FF8FB1"/>
<path d="M52 88 q8 12 16 0 z" fill="#2B211B" stroke="#2B211B" stroke-width="3" stroke-linejoin="round"/>
<ellipse cx="60" cy="93.5" rx="4" ry="2.4" fill="#FF6F91"/>
</svg>''';

class KLogo extends StatelessWidget {
  const KLogo({super.key, this.size = 48});
  final double size;
  @override
  Widget build(BuildContext context) =>
      SvgPicture.string(logoSvg, width: size, height: size, excludeFromSemantics: true);
}

class DishIllustration extends StatelessWidget {
  const DishIllustration(this.kind, {super.key, this.size = 44});
  final String kind;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.string(
        _dish[kind] ?? _dish['pot']!,
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
}

/// Dish illustration on its tinted rounded tile, as used in lists.
class DishTile extends StatelessWidget {
  const DishTile(this.kind, {super.key, this.size = 64});
  final String kind;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: dishTints[kind] ?? KColors.yellowSoft,
          borderRadius: BorderRadius.circular(size / 4),
          border: Border.all(color: KColors.ink, width: 2.5),
        ),
        alignment: Alignment.center,
        child: DishIllustration(kind, size: size * 0.7),
      );
}

class IngredientIcon extends StatelessWidget {
  const IngredientIcon(this.kind, {super.key, this.size = 24});
  final String kind;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.string(
        _ingredient[kind] ?? _ingredient['veg']!,
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
}

class StepIcon extends StatelessWidget {
  const StepIcon(this.kind, {super.key, this.size = 24});
  final String kind;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.string(
        _step[kind] ?? _step['spoon']!,
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
}
