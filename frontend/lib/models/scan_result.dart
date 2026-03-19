import 'dart:convert';

class RiskSource {
  RiskSource({
    required this.source,
    required this.score,
    required this.verdict,
    required this.details,
  });

  final String source;
  final double score;
  final String verdict;
  final Map<String, dynamic> details;

  factory RiskSource.fromJson(Map<String, dynamic> json) {
    return RiskSource(
      source: json['source'] as String? ?? 'Unknown',
      score: (json['score'] as num?)?.toDouble() ?? 0,
      verdict: json['verdict'] as String? ?? 'unknown',
      details: Map<String, dynamic>.from(json['details'] as Map? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'source': source,
      'score': score,
      'verdict': verdict,
      'details': details,
    };
  }
}

class ScanResult {
  ScanResult({
    required this.id,
    required this.scanType,
    required this.inputValue,
    required this.riskLevel,
    required this.score,
    required this.explanation,
    required this.createdAt,
    required this.sources,
    required this.metadata,
    this.classification,
    this.confidence,
    this.feedback,
  });

  final String id;
  final String scanType;
  final String inputValue;
  final String riskLevel;
  final int score;
  final String explanation;
  final DateTime createdAt;
  final List<RiskSource> sources;
  final Map<String, dynamic> metadata;
  final String? classification;
  final double? confidence;
  final String? feedback;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now();
    final input = json['input_value'] as String? ?? '';
    return ScanResult(
      id: json['id'] as String? ??
          '${createdAt.millisecondsSinceEpoch}_${input.hashCode.abs()}',
      scanType: json['scan_type'] as String? ?? 'link',
      inputValue: input,
      riskLevel: json['risk_level'] as String? ?? 'safe',
      score: json['score'] as int? ?? 0,
      explanation: json['explanation'] as String? ?? '',
      createdAt: createdAt,
      classification: json['classification'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      feedback: json['feedback'] as String?,
      sources: ((json['sources'] as List<dynamic>?) ?? [])
          .map((item) => RiskSource.fromJson(item as Map<String, dynamic>))
          .toList(),
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'scan_type': scanType,
      'input_value': inputValue,
      'risk_level': riskLevel,
      'score': score,
      'explanation': explanation,
      'created_at': createdAt.toIso8601String(),
      'classification': classification,
      'confidence': confidence,
      'feedback': feedback,
      'sources': sources.map((item) => item.toJson()).toList(),
      'metadata': metadata,
    };
  }

  ScanResult copyWith({
    String? feedback,
  }) {
    return ScanResult(
      id: id,
      scanType: scanType,
      inputValue: inputValue,
      riskLevel: riskLevel,
      score: score,
      explanation: explanation,
      createdAt: createdAt,
      sources: sources,
      metadata: metadata,
      classification: classification,
      confidence: confidence,
      feedback: feedback ?? this.feedback,
    );
  }

  static String encodeList(List<ScanResult> items) {
    return jsonEncode(items.map((item) => item.toJson()).toList());
  }

  static List<ScanResult> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => ScanResult.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
