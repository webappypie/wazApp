// lib/features/daily_discover/status_templates/template_catalog.dart
//
// Loads assets/discover/templates.json (compact rows) into DesignSpecs and enforces the catalogue rules:
// unique ids, and no two designs in a group with the same motif + layout (so templates are genuinely
// distinct, not recoloured copies).

import 'dart:convert';

import 'design_spec.dart';

class TemplateCatalog {
  TemplateCatalog(this.all) {
    final ids = <String>{};
    final sigs = <String>{};
    for (final s in all) {
      if (!ids.add(s.id)) throw FormatException('Duplicate template id ${s.id}');
      if (!sigs.add(s.visualSignature)) throw FormatException('Template ${s.id} repeats ${s.visualSignature}');
    }
  }

  final List<DesignSpec> all;

  factory TemplateCatalog.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final fields = [for (final f in j['fields'] as List) f as String];
    final specs = <DesignSpec>[];
    for (final row in j['rows'] as List) {
      final values = row as List;
      if (values.length != fields.length) throw FormatException('Template row has ${values.length} values: $row');
      final m = <String, dynamic>{};
      for (var i = 0; i < fields.length; i++) {
        final v = values[i] as String;
        if (v.isEmpty) continue;
        m[fields[i]] = switch (fields[i]) {
          'bgColors' || 'motifColors' => [for (final c in v.split(',')) '#${c.trim()}'],
          'headingColor' || 'bodyColor' || 'panelColor' => '#$v',
          _ => v,
        };
      }
      specs.add(DesignSpec.fromJson(m));
    }
    return TemplateCatalog(specs);
  }

  List<DesignSpec> forGroup(String group) => [for (final s in all) if (s.group == group) s];

  DesignSpec? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  Set<String> get groups => {for (final s in all) s.group};
}
