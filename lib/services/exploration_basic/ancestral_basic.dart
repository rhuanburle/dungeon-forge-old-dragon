part of '../exploration_service.dart';

AncestralDiscovery generateAncestralDiscoveryBasicImpl(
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

  final description = service._getAncestralDescription(
    type,
    condition,
    material,
    state,
    guardianText,
  );
  final details = service._getAncestralDetails(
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
  );
}
