part of '../exploration_service.dart';

/// Rios, estradas ou ilhas para um Hex comum (coluna "Outro Hex" da 4.25,
/// Guia Ermos p. 62).
RiversRoadsIslands generateDetailedRiversRoadsIslandsImpl(
  ExplorationService service,
) => service.generateRiversRoadsIslands(isOcean: false, hasRiver: false);
