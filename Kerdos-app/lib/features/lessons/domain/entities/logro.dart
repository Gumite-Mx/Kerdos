import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Logro extends Equatable {
  final String id;
  final String categoria;
  final String titulo;
  final String descripcion;
  final String icono;
  final int orden;
  final bool unlocked;
  final DateTime? desbloqueadoEn;

  const Logro({
    required this.id,
    required this.categoria,
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.orden,
    this.unlocked = false,
    this.desbloqueadoEn,
  });

  factory Logro.fromSupabase(
    Map<String, dynamic> json, {
    bool unlocked = false,
    String? desbloqueadoEn,
  }) {
    return Logro(
      id: json['id'] as String,
      categoria: json['categoria'] as String,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String,
      icono: json['icono'] as String,
      orden: json['orden'] as int? ?? 0,
      unlocked: unlocked,
      desbloqueadoEn:
          desbloqueadoEn != null ? DateTime.tryParse(desbloqueadoEn) : null,
    );
  }

  IconData get iconData {
    return switch (icono) {
      'directions_walk_rounded' => Icons.directions_walk_rounded,
      'school_rounded' => Icons.school_rounded,
      'auto_stories_rounded' => Icons.auto_stories_rounded,
      'military_tech_rounded' => Icons.military_tech_rounded,
      'local_fire_department_rounded' => Icons.local_fire_department_rounded,
      'monetization_on_rounded' => Icons.monetization_on_rounded,
      'account_balance_wallet_rounded' => Icons.account_balance_wallet_rounded,
      'diamond_rounded' => Icons.diamond_rounded,
      'savings_rounded' => Icons.savings_rounded,
      'trending_up_rounded' => Icons.trending_up_rounded,
      'workspace_premium_rounded' => Icons.workspace_premium_rounded,
      'emoji_events_rounded' => Icons.emoji_events_rounded,
      _ => Icons.emoji_events_rounded,
    };
  }

  @override
  List<Object?> get props => [
    id,
    categoria,
    titulo,
    descripcion,
    icono,
    orden,
    unlocked,
    desbloqueadoEn,
  ];
}
