part of '../exploration_service.dart';

/// Castelo ou forte completo (Tabelas 4.30-4.32, Guia Ermos p. 67-68).
CastleFort generateDetailedCastleFortImpl(
  ExplorationService service, {
  required HexTerrain terrain,
}) => service.generateCastleFort(terrain: terrain);
