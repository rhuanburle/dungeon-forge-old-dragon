part of '../exploration_service.dart';

/// Covil completo (Tabela 4.13 e seguintes, Guia Ermos p. 55-61).
Lair generateDetailedLairImpl(
  ExplorationService service, {
  required HexTerrain terrain,
}) => service.generateLair(terrain: terrain);
