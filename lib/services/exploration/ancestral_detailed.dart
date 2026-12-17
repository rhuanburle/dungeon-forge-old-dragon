part of '../exploration_service.dart';

AncestralDiscovery generateDetailedAncestralDiscoveryImpl(
  ExplorationService service,
) {
  final typeRoll = service._dados.rollDice(1, 6);
  final conditionRoll = service._dados.rollDice(1, 6);
  final materialRoll = service._dados.rollDice(1, 6);
  final stateRoll = service._dados.rollDice(1, 6);
  final guardianRoll = service._dados.rollDice(1, 6);

  final type = service._getAncestralThingType(typeRoll);
  final condition = service._getAncestralCondition(conditionRoll);
  final material = service._getAncestralMaterial(materialRoll);
  final state = service._getAncestralState(stateRoll);
  final guardian = service._getAncestralGuardian(guardianRoll);
  final guardianText = service._resolveAncestralGuardian(guardian);

  final specificDetails = service._generateAncestralSpecificDetails(type);

  final description = service._generateDetailedAncestralDescription(
    type,
    condition,
    material,
    state,
    guardianText,
  );

  final details = service._generateDetailedAncestralDetails(
    type,
    condition,
    material,
    state,
    guardianText,
  );

  return AncestralDiscovery(
    type: type,
    condition: condition,
    material: material,
    state: state,
    guardian: guardian,
    description: description,
    details: details,
    specificType: specificDetails['type'],
    specificSize: specificDetails['size'],
    specificCondition: specificDetails['condition'],
    specificPower: specificDetails['power'],
    specificSubtype: specificDetails['subtype'],
  );
}
