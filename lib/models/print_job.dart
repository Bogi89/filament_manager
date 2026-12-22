import 'package:flutter/material.dart';

import 'extended_costs.dart';

class PrintJob {
  /// Only these breakdown entries represent signed differences.
  static const signedCostBreakdownKeys = <String>{
    'manualAdjustment',
    'actualProfit',
  };

  String projectName;
  String? filamentId;
  String filamentBrand;
  String material;
  String variant;
  Color color;
  List<Color> colors;
  List<String> colorNames;
  double weightUsed;

  /// Druckdauer in Minuten.
  double printMinutes;

  double totalCost;
  DateTime date;
  ExtendedCosts extendedCosts;
  Map<String, double> costBreakdown;
  double? sellingPrice;
  bool stockDeducted;
  Map<String, double> spoolUsage;
  Map<String, double> calculationInputs;

  PrintJob({
    required this.projectName,
    this.filamentId,
    required this.filamentBrand,
    required this.material,
    required this.variant,
    required this.color,
    List<Color>? colors,
    List<String>? colorNames,
    required this.weightUsed,
    required this.printMinutes,
    required this.totalCost,
    required this.date,
    ExtendedCosts? extendedCosts,
    Map<String, double>? costBreakdown,
    this.sellingPrice,
    this.stockDeducted = false,
    Map<String, double>? spoolUsage,
    Map<String, double>? calculationInputs,
  }) : colors = List<Color>.from(colors ?? [color]),
       colorNames = List<String>.from(colorNames ?? const []),
       extendedCosts = extendedCosts ?? ExtendedCosts(),
       costBreakdown = Map<String, double>.from(costBreakdown ?? const {}),
       spoolUsage = Map<String, double>.from(spoolUsage ?? const {}),
       calculationInputs = Map<String, double>.from(
         calculationInputs ?? const {},
       );

  /// Serialisiert den Druckauftrag für lokale Speicherung und Firestore.
  ///
  /// printMinutes:
  /// Aktuelles Datenformat ab FilaLog v1.2.
  ///
  /// printHours:
  /// Legacy-Feld für ältere App-Versionen (v1.1.1).
  ///
  /// Beide Felder müssen dieselbe Druckdauer repräsentieren.
  Map<String, dynamic> toJson() => {
    'projectName': projectName,
    'filamentId': filamentId,
    'filamentBrand': filamentBrand,
    'material': material,
    'variant': variant,
    'color': color.toARGB32(),
    'colors': colors.map((c) => c.toARGB32()).toList(),
    'colorNames': colorNames,
    'weightUsed': weightUsed,
    'printMinutes': printMinutes,
    'printHours': printMinutes / 60.0,
    'totalCost': totalCost,
    'date': date.toIso8601String(),
    'extendedCosts': extendedCosts.toJson(),
    'costBreakdown': costBreakdown,
    'sellingPrice': sellingPrice,
    'stockDeducted': stockDeducted,
    'spoolUsage': spoolUsage,
    'calculationInputs': calculationInputs,
  };

  factory PrintJob.fromJson(Map<String, dynamic> json) {
    final rawExtendedCosts = json['extendedCosts'];
    final rawBreakdown = json['costBreakdown'];

    ExtendedCosts extendedCosts = ExtendedCosts();

    if (rawExtendedCosts is Map) {
      extendedCosts = ExtendedCosts.fromJson(
        Map<String, dynamic>.from(rawExtendedCosts),
      );
    }

    final breakdown = <String, double>{};

    if (rawBreakdown is Map) {
      for (final entry in rawBreakdown.entries) {
        final value = entry.value;
        double? number;

        if (value is num) {
          number = value.toDouble();
        } else if (value is String) {
          number = double.tryParse(value.replaceAll(',', '.'));
        }

        final key = entry.key.toString();
        if (number != null &&
            number.isFinite &&
            (number >= 0 || signedCostBreakdownKeys.contains(key))) {
          breakdown[key] = number;
        }
      }
    }

    double? sellingPrice;
    final rawSellingPrice = json['sellingPrice'];

    if (rawSellingPrice is num) {
      sellingPrice = rawSellingPrice.toDouble();
    } else if (rawSellingPrice is String) {
      sellingPrice = double.tryParse(rawSellingPrice.replaceAll(',', '.'));
    }

    if (sellingPrice != null && (!sellingPrice.isFinite || sellingPrice < 0)) {
      sellingPrice = null;
    }

    final rawColors = json['colors'];

    final parsedColors = rawColors is List
        ? rawColors.whereType<num>().map((c) => Color(c.toInt())).toList()
        : <Color>[];

    final rawNames = json['colorNames'];

    final parsedNames = rawNames is List
        ? rawNames.map((n) => n.toString()).toList()
        : <String>[];

    // Das aktuelle Datenformat speichert Minuten.
    // Alte Druckaufträge enthalten ausschließlich printHours.
    //
    // printMinutes hat Vorrang, wenn beide Felder existieren.
    // Legacy-Stunden werden korrekt in Minuten umgerechnet.
    final double printMinutes = _parsePrintMinutes(json);

    return PrintJob(
      projectName: json['projectName']?.toString() ?? '',
      filamentId: json['filamentId']?.toString(),
      filamentBrand: json['filamentBrand']?.toString() ?? '',
      material: json['material']?.toString() ?? '',
      variant: json['variant']?.toString() ?? '',
      color: Color((json['color'] as num).toInt()),
      colors: parsedColors.isEmpty ? null : parsedColors,
      colorNames: parsedNames,
      weightUsed: (json['weightUsed'] as num).toDouble(),
      printMinutes: printMinutes,
      totalCost: (json['totalCost'] as num).toDouble(),
      date: DateTime.parse(json['date'].toString()),
      extendedCosts: extendedCosts,
      costBreakdown: breakdown,
      sellingPrice: sellingPrice,
      stockDeducted: json['stockDeducted'] == true,
      spoolUsage: _parseSpoolUsage(json['spoolUsage']),
      calculationInputs: _parseCalculationInputs(json['calculationInputs']),
    );
  }

  /// Liest aktuelle und ältere Druckdauerformate.
  ///
  /// Aktuell: printMinutes (Minuten)
  /// Legacy:  printHours (Stunden)
  static double _parsePrintMinutes(Map<String, dynamic> json) {
    final rawMinutes = json['printMinutes'];

    if (rawMinutes != null) {
      final minutes = _parseNonNegativeNumber(rawMinutes);

      if (minutes != null) {
        return minutes;
      }
    }

    final rawHours = json['printHours'];

    if (rawHours != null) {
      final hours = _parseNonNegativeNumber(rawHours);

      if (hours != null) {
        return hours * 60.0;
      }
    }

    return 0.0;
  }

  static double? _parseNonNegativeNumber(dynamic raw) {
    double? value;

    if (raw is num) {
      value = raw.toDouble();
    } else if (raw is String) {
      value = double.tryParse(raw.trim().replaceAll(',', '.'));
    }

    if (value == null || !value.isFinite || value < 0) {
      return null;
    }

    return value;
  }

  static Map<String, double> _parseSpoolUsage(dynamic raw) {
    final result = <String, double>{};

    if (raw is Map) {
      for (final entry in raw.entries) {
        final value = entry.value;

        final amount = value is num
            ? value.toDouble()
            : double.tryParse(value.toString());

        if (amount != null && amount.isFinite && amount > 0) {
          result[entry.key.toString()] = amount;
        }
      }
    }

    return result;
  }

  static Map<String, double> _parseCalculationInputs(dynamic raw) {
    final result = <String, double>{};

    if (raw is Map) {
      for (final entry in raw.entries) {
        final value = entry.value;

        final number = value is num
            ? value.toDouble()
            : double.tryParse(value.toString().replaceAll(',', '.'));

        if (number != null && number.isFinite && number >= 0) {
          result[entry.key.toString()] = number;
        }
      }
    }

    return result;
  }

  PrintJob copyWith({
    String? projectName,
    String? filamentId,
    String? filamentBrand,
    String? material,
    String? variant,
    Color? color,
    List<Color>? colors,
    List<String>? colorNames,
    double? weightUsed,
    double? printMinutes,
    double? totalCost,
    DateTime? date,
    ExtendedCosts? extendedCosts,
    Map<String, double>? costBreakdown,
    double? sellingPrice,
    bool? stockDeducted,
    Map<String, double>? spoolUsage,
    Map<String, double>? calculationInputs,
  }) {
    return PrintJob(
      projectName: projectName ?? this.projectName,
      filamentId: filamentId ?? this.filamentId,
      filamentBrand: filamentBrand ?? this.filamentBrand,
      material: material ?? this.material,
      variant: variant ?? this.variant,
      color: color ?? this.color,
      colors: colors ?? this.colors,
      colorNames: colorNames ?? this.colorNames,
      weightUsed: weightUsed ?? this.weightUsed,
      printMinutes: printMinutes ?? this.printMinutes,
      totalCost: totalCost ?? this.totalCost,
      date: date ?? this.date,
      extendedCosts: extendedCosts ?? this.extendedCosts,
      costBreakdown: costBreakdown ?? this.costBreakdown,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stockDeducted: stockDeducted ?? this.stockDeducted,
      spoolUsage: spoolUsage ?? this.spoolUsage,
      calculationInputs: calculationInputs ?? this.calculationInputs,
    );
  }
}
