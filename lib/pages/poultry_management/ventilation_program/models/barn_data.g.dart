// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'barn_data.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBarnDataCollection on Isar {
  IsarCollection<BarnData> get barnDatas => this.collection();
}

const BarnDataSchema = CollectionSchema(
  name: r'BarnData',
  id: -4556815251091830228,
  properties: {
    r'airSpeedSensorCount': PropertySchema(
      id: 0,
      name: r'airSpeedSensorCount',
      type: IsarType.long,
    ),
    r'airSpeedSensorPositions': PropertySchema(
      id: 1,
      name: r'airSpeedSensorPositions',
      type: IsarType.string,
    ),
    r'ammoniaSensorCount': PropertySchema(
      id: 2,
      name: r'ammoniaSensorCount',
      type: IsarType.long,
    ),
    r'ammoniaSensorPositions': PropertySchema(
      id: 3,
      name: r'ammoniaSensorPositions',
      type: IsarType.string,
    ),
    r'barnHeight': PropertySchema(
      id: 4,
      name: r'barnHeight',
      type: IsarType.double,
    ),
    r'barnLength': PropertySchema(
      id: 5,
      name: r'barnLength',
      type: IsarType.double,
    ),
    r'barnType': PropertySchema(
      id: 6,
      name: r'barnType',
      type: IsarType.byte,
      enumMap: _BarnDatabarnTypeEnumValueMap,
    ),
    r'barnWidth': PropertySchema(
      id: 7,
      name: r'barnWidth',
      type: IsarType.double,
    ),
    r'circulationFanCapacity': PropertySchema(
      id: 8,
      name: r'circulationFanCapacity',
      type: IsarType.double,
    ),
    r'circulationFanCount': PropertySchema(
      id: 9,
      name: r'circulationFanCount',
      type: IsarType.long,
    ),
    r'circulationFanPositions': PropertySchema(
      id: 10,
      name: r'circulationFanPositions',
      type: IsarType.string,
    ),
    r'co2SensorCount': PropertySchema(
      id: 11,
      name: r'co2SensorCount',
      type: IsarType.long,
    ),
    r'co2SensorPositions': PropertySchema(
      id: 12,
      name: r'co2SensorPositions',
      type: IsarType.string,
    ),
    r'coolingPadHeight': PropertySchema(
      id: 13,
      name: r'coolingPadHeight',
      type: IsarType.double,
    ),
    r'coolingPadLength': PropertySchema(
      id: 14,
      name: r'coolingPadLength',
      type: IsarType.double,
    ),
    r'coolingPadPlacement': PropertySchema(
      id: 15,
      name: r'coolingPadPlacement',
      type: IsarType.byte,
      enumMap: _BarnDatacoolingPadPlacementEnumValueMap,
    ),
    r'coolingPadThickness': PropertySchema(
      id: 16,
      name: r'coolingPadThickness',
      type: IsarType.double,
    ),
    r'createdAt': PropertySchema(
      id: 17,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'exhaustCapacities': PropertySchema(
      id: 18,
      name: r'exhaustCapacities',
      type: IsarType.string,
    ),
    r'exhaustFanCapacity': PropertySchema(
      id: 19,
      name: r'exhaustFanCapacity',
      type: IsarType.double,
    ),
    r'exhaustFanCount': PropertySchema(
      id: 20,
      name: r'exhaustFanCount',
      type: IsarType.long,
    ),
    r'exhaustFanEfficiency': PropertySchema(
      id: 21,
      name: r'exhaustFanEfficiency',
      type: IsarType.double,
    ),
    r'fanPlacement': PropertySchema(
      id: 22,
      name: r'fanPlacement',
      type: IsarType.byte,
      enumMap: _BarnDatafanPlacementEnumValueMap,
    ),
    r'farmingType': PropertySchema(
      id: 23,
      name: r'farmingType',
      type: IsarType.byte,
      enumMap: _BarnDatafarmingTypeEnumValueMap,
    ),
    r'hasAirSpeedSensor': PropertySchema(
      id: 24,
      name: r'hasAirSpeedSensor',
      type: IsarType.bool,
    ),
    r'hasAmmoniaSensor': PropertySchema(
      id: 25,
      name: r'hasAmmoniaSensor',
      type: IsarType.bool,
    ),
    r'hasCO2Sensor': PropertySchema(
      id: 26,
      name: r'hasCO2Sensor',
      type: IsarType.bool,
    ),
    r'hasCoolingPad': PropertySchema(
      id: 27,
      name: r'hasCoolingPad',
      type: IsarType.bool,
    ),
    r'hasHumiditySensor': PropertySchema(
      id: 28,
      name: r'hasHumiditySensor',
      type: IsarType.bool,
    ),
    r'hasPressureSensor': PropertySchema(
      id: 29,
      name: r'hasPressureSensor',
      type: IsarType.bool,
    ),
    r'hasTempSensor': PropertySchema(
      id: 30,
      name: r'hasTempSensor',
      type: IsarType.bool,
    ),
    r'hasVariableExhaustCapacity': PropertySchema(
      id: 31,
      name: r'hasVariableExhaustCapacity',
      type: IsarType.bool,
    ),
    r'heaterCapacityBTU': PropertySchema(
      id: 32,
      name: r'heaterCapacityBTU',
      type: IsarType.double,
    ),
    r'heaterCount': PropertySchema(
      id: 33,
      name: r'heaterCount',
      type: IsarType.long,
    ),
    r'heaterPositions': PropertySchema(
      id: 34,
      name: r'heaterPositions',
      type: IsarType.string,
    ),
    r'heaterType': PropertySchema(
      id: 35,
      name: r'heaterType',
      type: IsarType.byte,
      enumMap: _BarnDataheaterTypeEnumValueMap,
    ),
    r'humiditySensorCount': PropertySchema(
      id: 36,
      name: r'humiditySensorCount',
      type: IsarType.long,
    ),
    r'humiditySensorPositions': PropertySchema(
      id: 37,
      name: r'humiditySensorPositions',
      type: IsarType.string,
    ),
    r'insulationLevel': PropertySchema(
      id: 38,
      name: r'insulationLevel',
      type: IsarType.byte,
      enumMap: _BarnDatainsulationLevelEnumValueMap,
    ),
    r'name': PropertySchema(
      id: 39,
      name: r'name',
      type: IsarType.string,
    ),
    r'notes': PropertySchema(
      id: 40,
      name: r'notes',
      type: IsarType.string,
    ),
    r'pressureSensorCount': PropertySchema(
      id: 41,
      name: r'pressureSensorCount',
      type: IsarType.long,
    ),
    r'pressureSensorPositions': PropertySchema(
      id: 42,
      name: r'pressureSensorPositions',
      type: IsarType.string,
    ),
    r'roofMaterial': PropertySchema(
      id: 43,
      name: r'roofMaterial',
      type: IsarType.byte,
      enumMap: _BarnDataroofMaterialEnumValueMap,
    ),
    r'tempSensorCount': PropertySchema(
      id: 44,
      name: r'tempSensorCount',
      type: IsarType.long,
    ),
    r'tempSensorPositions': PropertySchema(
      id: 45,
      name: r'tempSensorPositions',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 46,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'wallMaterial': PropertySchema(
      id: 47,
      name: r'wallMaterial',
      type: IsarType.byte,
      enumMap: _BarnDatawallMaterialEnumValueMap,
    ),
    r'windowCount': PropertySchema(
      id: 48,
      name: r'windowCount',
      type: IsarType.long,
    ),
    r'windowDistribution': PropertySchema(
      id: 49,
      name: r'windowDistribution',
      type: IsarType.byte,
      enumMap: _BarnDatawindowDistributionEnumValueMap,
    ),
    r'windowHeight': PropertySchema(
      id: 50,
      name: r'windowHeight',
      type: IsarType.double,
    ),
    r'windowSillHeight': PropertySchema(
      id: 51,
      name: r'windowSillHeight',
      type: IsarType.double,
    ),
    r'windowWidth': PropertySchema(
      id: 52,
      name: r'windowWidth',
      type: IsarType.double,
    )
  },
  estimateSize: _barnDataEstimateSize,
  serialize: _barnDataSerialize,
  deserialize: _barnDataDeserialize,
  deserializeProp: _barnDataDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _barnDataGetId,
  getLinks: _barnDataGetLinks,
  attach: _barnDataAttach,
  version: '3.1.0+1',
);

int _barnDataEstimateSize(
  BarnData object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.airSpeedSensorPositions.length * 3;
  bytesCount += 3 + object.ammoniaSensorPositions.length * 3;
  bytesCount += 3 + object.circulationFanPositions.length * 3;
  bytesCount += 3 + object.co2SensorPositions.length * 3;
  bytesCount += 3 + object.exhaustCapacities.length * 3;
  bytesCount += 3 + object.heaterPositions.length * 3;
  bytesCount += 3 + object.humiditySensorPositions.length * 3;
  bytesCount += 3 + object.name.length * 3;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.pressureSensorPositions.length * 3;
  bytesCount += 3 + object.tempSensorPositions.length * 3;
  return bytesCount;
}

void _barnDataSerialize(
  BarnData object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.airSpeedSensorCount);
  writer.writeString(offsets[1], object.airSpeedSensorPositions);
  writer.writeLong(offsets[2], object.ammoniaSensorCount);
  writer.writeString(offsets[3], object.ammoniaSensorPositions);
  writer.writeDouble(offsets[4], object.barnHeight);
  writer.writeDouble(offsets[5], object.barnLength);
  writer.writeByte(offsets[6], object.barnType.index);
  writer.writeDouble(offsets[7], object.barnWidth);
  writer.writeDouble(offsets[8], object.circulationFanCapacity);
  writer.writeLong(offsets[9], object.circulationFanCount);
  writer.writeString(offsets[10], object.circulationFanPositions);
  writer.writeLong(offsets[11], object.co2SensorCount);
  writer.writeString(offsets[12], object.co2SensorPositions);
  writer.writeDouble(offsets[13], object.coolingPadHeight);
  writer.writeDouble(offsets[14], object.coolingPadLength);
  writer.writeByte(offsets[15], object.coolingPadPlacement.index);
  writer.writeDouble(offsets[16], object.coolingPadThickness);
  writer.writeDateTime(offsets[17], object.createdAt);
  writer.writeString(offsets[18], object.exhaustCapacities);
  writer.writeDouble(offsets[19], object.exhaustFanCapacity);
  writer.writeLong(offsets[20], object.exhaustFanCount);
  writer.writeDouble(offsets[21], object.exhaustFanEfficiency);
  writer.writeByte(offsets[22], object.fanPlacement.index);
  writer.writeByte(offsets[23], object.farmingType.index);
  writer.writeBool(offsets[24], object.hasAirSpeedSensor);
  writer.writeBool(offsets[25], object.hasAmmoniaSensor);
  writer.writeBool(offsets[26], object.hasCO2Sensor);
  writer.writeBool(offsets[27], object.hasCoolingPad);
  writer.writeBool(offsets[28], object.hasHumiditySensor);
  writer.writeBool(offsets[29], object.hasPressureSensor);
  writer.writeBool(offsets[30], object.hasTempSensor);
  writer.writeBool(offsets[31], object.hasVariableExhaustCapacity);
  writer.writeDouble(offsets[32], object.heaterCapacityBTU);
  writer.writeLong(offsets[33], object.heaterCount);
  writer.writeString(offsets[34], object.heaterPositions);
  writer.writeByte(offsets[35], object.heaterType.index);
  writer.writeLong(offsets[36], object.humiditySensorCount);
  writer.writeString(offsets[37], object.humiditySensorPositions);
  writer.writeByte(offsets[38], object.insulationLevel.index);
  writer.writeString(offsets[39], object.name);
  writer.writeString(offsets[40], object.notes);
  writer.writeLong(offsets[41], object.pressureSensorCount);
  writer.writeString(offsets[42], object.pressureSensorPositions);
  writer.writeByte(offsets[43], object.roofMaterial.index);
  writer.writeLong(offsets[44], object.tempSensorCount);
  writer.writeString(offsets[45], object.tempSensorPositions);
  writer.writeDateTime(offsets[46], object.updatedAt);
  writer.writeByte(offsets[47], object.wallMaterial.index);
  writer.writeLong(offsets[48], object.windowCount);
  writer.writeByte(offsets[49], object.windowDistribution.index);
  writer.writeDouble(offsets[50], object.windowHeight);
  writer.writeDouble(offsets[51], object.windowSillHeight);
  writer.writeDouble(offsets[52], object.windowWidth);
}

BarnData _barnDataDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BarnData();
  object.airSpeedSensorCount = reader.readLong(offsets[0]);
  object.airSpeedSensorPositions = reader.readString(offsets[1]);
  object.ammoniaSensorCount = reader.readLong(offsets[2]);
  object.ammoniaSensorPositions = reader.readString(offsets[3]);
  object.barnHeight = reader.readDouble(offsets[4]);
  object.barnLength = reader.readDouble(offsets[5]);
  object.barnType =
      _BarnDatabarnTypeValueEnumMap[reader.readByteOrNull(offsets[6])] ??
          BarnType.closed;
  object.barnWidth = reader.readDouble(offsets[7]);
  object.circulationFanCapacity = reader.readDouble(offsets[8]);
  object.circulationFanCount = reader.readLong(offsets[9]);
  object.circulationFanPositions = reader.readString(offsets[10]);
  object.co2SensorCount = reader.readLong(offsets[11]);
  object.co2SensorPositions = reader.readString(offsets[12]);
  object.coolingPadHeight = reader.readDouble(offsets[13]);
  object.coolingPadLength = reader.readDouble(offsets[14]);
  object.coolingPadPlacement = _BarnDatacoolingPadPlacementValueEnumMap[
          reader.readByteOrNull(offsets[15])] ??
      CoolingPadPlacement.bothSides;
  object.coolingPadThickness = reader.readDouble(offsets[16]);
  object.createdAt = reader.readDateTime(offsets[17]);
  object.exhaustCapacities = reader.readString(offsets[18]);
  object.exhaustFanCapacity = reader.readDouble(offsets[19]);
  object.exhaustFanCount = reader.readLong(offsets[20]);
  object.exhaustFanEfficiency = reader.readDouble(offsets[21]);
  object.fanPlacement =
      _BarnDatafanPlacementValueEnumMap[reader.readByteOrNull(offsets[22])] ??
          FanPlacement.endWall;
  object.farmingType =
      _BarnDatafarmingTypeValueEnumMap[reader.readByteOrNull(offsets[23])] ??
          FarmingType.floor;
  object.hasAirSpeedSensor = reader.readBool(offsets[24]);
  object.hasAmmoniaSensor = reader.readBool(offsets[25]);
  object.hasCO2Sensor = reader.readBool(offsets[26]);
  object.hasCoolingPad = reader.readBool(offsets[27]);
  object.hasHumiditySensor = reader.readBool(offsets[28]);
  object.hasPressureSensor = reader.readBool(offsets[29]);
  object.hasTempSensor = reader.readBool(offsets[30]);
  object.hasVariableExhaustCapacity = reader.readBool(offsets[31]);
  object.heaterCapacityBTU = reader.readDouble(offsets[32]);
  object.heaterCount = reader.readLong(offsets[33]);
  object.heaterPositions = reader.readString(offsets[34]);
  object.heaterType =
      _BarnDataheaterTypeValueEnumMap[reader.readByteOrNull(offsets[35])] ??
          HeaterType.directGas;
  object.humiditySensorCount = reader.readLong(offsets[36]);
  object.humiditySensorPositions = reader.readString(offsets[37]);
  object.id = id;
  object.insulationLevel = _BarnDatainsulationLevelValueEnumMap[
          reader.readByteOrNull(offsets[38])] ??
      InsulationLevel.excellent;
  object.name = reader.readString(offsets[39]);
  object.notes = reader.readStringOrNull(offsets[40]);
  object.pressureSensorCount = reader.readLong(offsets[41]);
  object.pressureSensorPositions = reader.readString(offsets[42]);
  object.roofMaterial =
      _BarnDataroofMaterialValueEnumMap[reader.readByteOrNull(offsets[43])] ??
          RoofMaterial.legacy;
  object.tempSensorCount = reader.readLong(offsets[44]);
  object.tempSensorPositions = reader.readString(offsets[45]);
  object.updatedAt = reader.readDateTime(offsets[46]);
  object.wallMaterial =
      _BarnDatawallMaterialValueEnumMap[reader.readByteOrNull(offsets[47])] ??
          WallMaterial.legacy;
  object.windowCount = reader.readLong(offsets[48]);
  object.windowDistribution = _BarnDatawindowDistributionValueEnumMap[
          reader.readByteOrNull(offsets[49])] ??
      WindowDistribution.equal;
  object.windowHeight = reader.readDouble(offsets[50]);
  object.windowSillHeight = reader.readDoubleOrNull(offsets[51]);
  object.windowWidth = reader.readDouble(offsets[52]);
  return object;
}

P _barnDataDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (_BarnDatabarnTypeValueEnumMap[reader.readByteOrNull(offset)] ??
          BarnType.closed) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    case 11:
      return (reader.readLong(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readDouble(offset)) as P;
    case 14:
      return (reader.readDouble(offset)) as P;
    case 15:
      return (_BarnDatacoolingPadPlacementValueEnumMap[
              reader.readByteOrNull(offset)] ??
          CoolingPadPlacement.bothSides) as P;
    case 16:
      return (reader.readDouble(offset)) as P;
    case 17:
      return (reader.readDateTime(offset)) as P;
    case 18:
      return (reader.readString(offset)) as P;
    case 19:
      return (reader.readDouble(offset)) as P;
    case 20:
      return (reader.readLong(offset)) as P;
    case 21:
      return (reader.readDouble(offset)) as P;
    case 22:
      return (_BarnDatafanPlacementValueEnumMap[
              reader.readByteOrNull(offset)] ??
          FanPlacement.endWall) as P;
    case 23:
      return (_BarnDatafarmingTypeValueEnumMap[reader.readByteOrNull(offset)] ??
          FarmingType.floor) as P;
    case 24:
      return (reader.readBool(offset)) as P;
    case 25:
      return (reader.readBool(offset)) as P;
    case 26:
      return (reader.readBool(offset)) as P;
    case 27:
      return (reader.readBool(offset)) as P;
    case 28:
      return (reader.readBool(offset)) as P;
    case 29:
      return (reader.readBool(offset)) as P;
    case 30:
      return (reader.readBool(offset)) as P;
    case 31:
      return (reader.readBool(offset)) as P;
    case 32:
      return (reader.readDouble(offset)) as P;
    case 33:
      return (reader.readLong(offset)) as P;
    case 34:
      return (reader.readString(offset)) as P;
    case 35:
      return (_BarnDataheaterTypeValueEnumMap[reader.readByteOrNull(offset)] ??
          HeaterType.directGas) as P;
    case 36:
      return (reader.readLong(offset)) as P;
    case 37:
      return (reader.readString(offset)) as P;
    case 38:
      return (_BarnDatainsulationLevelValueEnumMap[
              reader.readByteOrNull(offset)] ??
          InsulationLevel.excellent) as P;
    case 39:
      return (reader.readString(offset)) as P;
    case 40:
      return (reader.readStringOrNull(offset)) as P;
    case 41:
      return (reader.readLong(offset)) as P;
    case 42:
      return (reader.readString(offset)) as P;
    case 43:
      return (_BarnDataroofMaterialValueEnumMap[
              reader.readByteOrNull(offset)] ??
          RoofMaterial.legacy) as P;
    case 44:
      return (reader.readLong(offset)) as P;
    case 45:
      return (reader.readString(offset)) as P;
    case 46:
      return (reader.readDateTime(offset)) as P;
    case 47:
      return (_BarnDatawallMaterialValueEnumMap[
              reader.readByteOrNull(offset)] ??
          WallMaterial.legacy) as P;
    case 48:
      return (reader.readLong(offset)) as P;
    case 49:
      return (_BarnDatawindowDistributionValueEnumMap[
              reader.readByteOrNull(offset)] ??
          WindowDistribution.equal) as P;
    case 50:
      return (reader.readDouble(offset)) as P;
    case 51:
      return (reader.readDoubleOrNull(offset)) as P;
    case 52:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _BarnDatabarnTypeEnumValueMap = {
  'closed': 0,
  'open': 1,
};
const _BarnDatabarnTypeValueEnumMap = {
  0: BarnType.closed,
  1: BarnType.open,
};
const _BarnDatacoolingPadPlacementEnumValueMap = {
  'bothSides': 0,
  'front': 1,
  'rightSide': 2,
  'leftSide': 3,
};
const _BarnDatacoolingPadPlacementValueEnumMap = {
  0: CoolingPadPlacement.bothSides,
  1: CoolingPadPlacement.front,
  2: CoolingPadPlacement.rightSide,
  3: CoolingPadPlacement.leftSide,
};
const _BarnDatafanPlacementEnumValueMap = {
  'endWall': 0,
  'sideWalls': 1,
  'endAndSide': 2,
};
const _BarnDatafanPlacementValueEnumMap = {
  0: FanPlacement.endWall,
  1: FanPlacement.sideWalls,
  2: FanPlacement.endAndSide,
};
const _BarnDatafarmingTypeEnumValueMap = {
  'floor': 0,
  'battery': 1,
};
const _BarnDatafarmingTypeValueEnumMap = {
  0: FarmingType.floor,
  1: FarmingType.battery,
};
const _BarnDataheaterTypeEnumValueMap = {
  'directGas': 0,
  'indirect': 1,
  'electric': 2,
};
const _BarnDataheaterTypeValueEnumMap = {
  0: HeaterType.directGas,
  1: HeaterType.indirect,
  2: HeaterType.electric,
};
const _BarnDatainsulationLevelEnumValueMap = {
  'excellent': 0,
  'average': 1,
  'weak': 2,
};
const _BarnDatainsulationLevelValueEnumMap = {
  0: InsulationLevel.excellent,
  1: InsulationLevel.average,
  2: InsulationLevel.weak,
};
const _BarnDataroofMaterialEnumValueMap = {
  'legacy': 0,
  'metalNoInsulation': 1,
  'metalWithFoil': 2,
  'asbestosCement': 3,
  'sandwich5cm': 4,
  'sandwich10cm': 5,
  'metalFiberglass10cm': 6,
  'puSpray5cm': 7,
  'concreteSlab': 8,
  'woodReedStraw': 9,
};
const _BarnDataroofMaterialValueEnumMap = {
  0: RoofMaterial.legacy,
  1: RoofMaterial.metalNoInsulation,
  2: RoofMaterial.metalWithFoil,
  3: RoofMaterial.asbestosCement,
  4: RoofMaterial.sandwich5cm,
  5: RoofMaterial.sandwich10cm,
  6: RoofMaterial.metalFiberglass10cm,
  7: RoofMaterial.puSpray5cm,
  8: RoofMaterial.concreteSlab,
  9: RoofMaterial.woodReedStraw,
};
const _BarnDatawallMaterialEnumValueMap = {
  'legacy': 0,
  'brick12': 1,
  'brick25': 2,
  'brickFoam5cm': 3,
  'concreteBlock20': 4,
  'sandwich5cm': 5,
  'sandwich10cm': 6,
  'metalSheet': 7,
  'plasticCurtain': 8,
};
const _BarnDatawallMaterialValueEnumMap = {
  0: WallMaterial.legacy,
  1: WallMaterial.brick12,
  2: WallMaterial.brick25,
  3: WallMaterial.brickFoam5cm,
  4: WallMaterial.concreteBlock20,
  5: WallMaterial.sandwich5cm,
  6: WallMaterial.sandwich10cm,
  7: WallMaterial.metalSheet,
  8: WallMaterial.plasticCurtain,
};
const _BarnDatawindowDistributionEnumValueMap = {
  'equal': 0,
  'rightOnly': 1,
  'leftOnly': 2,
};
const _BarnDatawindowDistributionValueEnumMap = {
  0: WindowDistribution.equal,
  1: WindowDistribution.rightOnly,
  2: WindowDistribution.leftOnly,
};

Id _barnDataGetId(BarnData object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _barnDataGetLinks(BarnData object) {
  return [];
}

void _barnDataAttach(IsarCollection<dynamic> col, Id id, BarnData object) {
  object.id = id;
}

extension BarnDataQueryWhereSort on QueryBuilder<BarnData, BarnData, QWhere> {
  QueryBuilder<BarnData, BarnData, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BarnDataQueryWhere on QueryBuilder<BarnData, BarnData, QWhereClause> {
  QueryBuilder<BarnData, BarnData, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension BarnDataQueryFilter
    on QueryBuilder<BarnData, BarnData, QFilterCondition> {
  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'airSpeedSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'airSpeedSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'airSpeedSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'airSpeedSensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'airSpeedSensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'airSpeedSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'airSpeedSensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'airSpeedSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      airSpeedSensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'airSpeedSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ammoniaSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ammoniaSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ammoniaSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ammoniaSensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ammoniaSensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ammoniaSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ammoniaSensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ammoniaSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      ammoniaSensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ammoniaSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnHeightEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnHeightGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'barnHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnHeightLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'barnHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnHeightBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'barnHeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnLengthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnLengthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'barnLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnLengthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'barnLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnLengthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'barnLength',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnTypeEqualTo(
      BarnType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnTypeGreaterThan(
    BarnType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'barnType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnTypeLessThan(
    BarnType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'barnType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnTypeBetween(
    BarnType lower,
    BarnType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'barnType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnWidthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnWidthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'barnWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnWidthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'barnWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> barnWidthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'barnWidth',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCapacityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'circulationFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCapacityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'circulationFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCapacityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'circulationFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCapacityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'circulationFanCapacity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'circulationFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'circulationFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'circulationFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'circulationFanCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'circulationFanPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'circulationFanPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'circulationFanPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'circulationFanPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      circulationFanPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'circulationFanPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> co2SensorCountEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'co2SensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'co2SensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'co2SensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> co2SensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'co2SensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'co2SensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'co2SensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'co2SensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'co2SensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      co2SensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'co2SensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadHeightEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coolingPadHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadHeightGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coolingPadHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadHeightLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coolingPadHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadHeightBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coolingPadHeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadLengthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coolingPadLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadLengthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coolingPadLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadLengthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coolingPadLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadLengthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coolingPadLength',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadPlacementEqualTo(CoolingPadPlacement value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coolingPadPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadPlacementGreaterThan(
    CoolingPadPlacement value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coolingPadPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadPlacementLessThan(
    CoolingPadPlacement value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coolingPadPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadPlacementBetween(
    CoolingPadPlacement lower,
    CoolingPadPlacement upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coolingPadPlacement',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadThicknessEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coolingPadThickness',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadThicknessGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coolingPadThickness',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadThicknessLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coolingPadThickness',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      coolingPadThicknessBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coolingPadThickness',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> createdAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exhaustCapacities',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'exhaustCapacities',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'exhaustCapacities',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exhaustCapacities',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustCapacitiesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'exhaustCapacities',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCapacityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exhaustFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCapacityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exhaustFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCapacityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exhaustFanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCapacityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exhaustFanCapacity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exhaustFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exhaustFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exhaustFanCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exhaustFanCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanEfficiencyEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exhaustFanEfficiency',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanEfficiencyGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exhaustFanEfficiency',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanEfficiencyLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exhaustFanEfficiency',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      exhaustFanEfficiencyBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exhaustFanEfficiency',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> fanPlacementEqualTo(
      FanPlacement value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fanPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      fanPlacementGreaterThan(
    FanPlacement value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fanPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> fanPlacementLessThan(
    FanPlacement value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fanPlacement',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> fanPlacementBetween(
    FanPlacement lower,
    FanPlacement upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fanPlacement',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> farmingTypeEqualTo(
      FarmingType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'farmingType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      farmingTypeGreaterThan(
    FarmingType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'farmingType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> farmingTypeLessThan(
    FarmingType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'farmingType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> farmingTypeBetween(
    FarmingType lower,
    FarmingType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'farmingType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      hasAirSpeedSensorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasAirSpeedSensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      hasAmmoniaSensorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasAmmoniaSensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> hasCO2SensorEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasCO2Sensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> hasCoolingPadEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasCoolingPad',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      hasHumiditySensorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasHumiditySensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      hasPressureSensorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasPressureSensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> hasTempSensorEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasTempSensor',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      hasVariableExhaustCapacityEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasVariableExhaustCapacity',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterCapacityBTUEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heaterCapacityBTU',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterCapacityBTUGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'heaterCapacityBTU',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterCapacityBTULessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'heaterCapacityBTU',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterCapacityBTUBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'heaterCapacityBTU',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterCountEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heaterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'heaterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'heaterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'heaterCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'heaterPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'heaterPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'heaterPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heaterPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      heaterPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'heaterPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterTypeEqualTo(
      HeaterType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heaterType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterTypeGreaterThan(
    HeaterType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'heaterType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterTypeLessThan(
    HeaterType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'heaterType',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> heaterTypeBetween(
    HeaterType lower,
    HeaterType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'heaterType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'humiditySensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'humiditySensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'humiditySensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'humiditySensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'humiditySensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'humiditySensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'humiditySensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'humiditySensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      humiditySensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'humiditySensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      insulationLevelEqualTo(InsulationLevel value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'insulationLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      insulationLevelGreaterThan(
    InsulationLevel value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'insulationLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      insulationLevelLessThan(
    InsulationLevel value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'insulationLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      insulationLevelBetween(
    InsulationLevel lower,
    InsulationLevel upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'insulationLevel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'notes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pressureSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'pressureSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'pressureSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'pressureSensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'pressureSensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'pressureSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'pressureSensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pressureSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      pressureSensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'pressureSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> roofMaterialEqualTo(
      RoofMaterial value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roofMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      roofMaterialGreaterThan(
    RoofMaterial value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'roofMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> roofMaterialLessThan(
    RoofMaterial value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'roofMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> roofMaterialBetween(
    RoofMaterial lower,
    RoofMaterial upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'roofMaterial',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tempSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tempSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tempSensorCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tempSensorCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tempSensorPositions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tempSensorPositions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tempSensorPositions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tempSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      tempSensorPositionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tempSensorPositions',
        value: '',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> updatedAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> wallMaterialEqualTo(
      WallMaterial value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'wallMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      wallMaterialGreaterThan(
    WallMaterial value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'wallMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> wallMaterialLessThan(
    WallMaterial value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'wallMaterial',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> wallMaterialBetween(
    WallMaterial lower,
    WallMaterial upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'wallMaterial',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowCountEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'windowCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'windowCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'windowCount',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'windowCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowDistributionEqualTo(WindowDistribution value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'windowDistribution',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowDistributionGreaterThan(
    WindowDistribution value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'windowDistribution',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowDistributionLessThan(
    WindowDistribution value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'windowDistribution',
        value: value,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowDistributionBetween(
    WindowDistribution lower,
    WindowDistribution upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'windowDistribution',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowHeightEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'windowHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowHeightGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'windowHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowHeightLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'windowHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowHeightBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'windowHeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'windowSillHeight',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'windowSillHeight',
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'windowSillHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'windowSillHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'windowSillHeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowSillHeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'windowSillHeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowWidthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'windowWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition>
      windowWidthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'windowWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowWidthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'windowWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterFilterCondition> windowWidthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'windowWidth',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension BarnDataQueryObject
    on QueryBuilder<BarnData, BarnData, QFilterCondition> {}

extension BarnDataQueryLinks
    on QueryBuilder<BarnData, BarnData, QFilterCondition> {}

extension BarnDataQuerySortBy on QueryBuilder<BarnData, BarnData, QSortBy> {
  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByAirSpeedSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAirSpeedSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAirSpeedSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAirSpeedSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByAmmoniaSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAmmoniaSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAmmoniaSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByAmmoniaSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnLength', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnLength', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnWidth', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByBarnWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnWidth', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCirculationFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCirculationFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCirculationFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCirculationFanCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCirculationFanPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCirculationFanPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCo2SensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCo2SensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCo2SensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCo2SensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadLength', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadLength', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadPlacement', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCoolingPadPlacementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadPlacement', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCoolingPadThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadThickness', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByCoolingPadThicknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadThickness', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustCapacities() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustCapacities', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustCapacitiesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustCapacities', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByExhaustFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustFanCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByExhaustFanEfficiency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanEfficiency', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByExhaustFanEfficiencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanEfficiency', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByFanPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanPlacement', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByFanPlacementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanPlacement', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByFarmingType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'farmingType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByFarmingTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'farmingType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasAirSpeedSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAirSpeedSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasAirSpeedSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAirSpeedSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasAmmoniaSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAmmoniaSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasAmmoniaSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAmmoniaSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasCO2Sensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCO2Sensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasCO2SensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCO2Sensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasCoolingPad() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCoolingPad', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasCoolingPadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCoolingPad', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasHumiditySensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasHumiditySensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasHumiditySensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasHumiditySensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasPressureSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasPressureSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasPressureSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasPressureSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasTempSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTempSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHasTempSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTempSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByHasVariableExhaustCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasVariableExhaustCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByHasVariableExhaustCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasVariableExhaustCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterCapacityBTU() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCapacityBTU', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterCapacityBTUDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCapacityBTU', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHeaterTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByHumiditySensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByHumiditySensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByHumiditySensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByHumiditySensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByInsulationLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insulationLevel', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByInsulationLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insulationLevel', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByPressureSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByPressureSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByPressureSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByPressureSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByRoofMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roofMaterial', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByRoofMaterialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roofMaterial', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByTempSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByTempSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByTempSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByTempSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWallMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wallMaterial', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWallMaterialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wallMaterial', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowDistribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowDistribution', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      sortByWindowDistributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowDistribution', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowSillHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowSillHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowSillHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowSillHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowWidth', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> sortByWindowWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowWidth', Sort.desc);
    });
  }
}

extension BarnDataQuerySortThenBy
    on QueryBuilder<BarnData, BarnData, QSortThenBy> {
  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByAirSpeedSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAirSpeedSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAirSpeedSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAirSpeedSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airSpeedSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByAmmoniaSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAmmoniaSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAmmoniaSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByAmmoniaSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ammoniaSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnLength', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnLength', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnWidth', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByBarnWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnWidth', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCirculationFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCirculationFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCirculationFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCirculationFanCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCirculationFanPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCirculationFanPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'circulationFanPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCo2SensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCo2SensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCo2SensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCo2SensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'co2SensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadLength', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadLength', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadPlacement', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCoolingPadPlacementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadPlacement', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCoolingPadThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadThickness', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByCoolingPadThicknessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coolingPadThickness', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustCapacities() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustCapacities', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustCapacitiesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustCapacities', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByExhaustFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustFanCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByExhaustFanEfficiency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanEfficiency', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByExhaustFanEfficiencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'exhaustFanEfficiency', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByFanPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanPlacement', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByFanPlacementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanPlacement', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByFarmingType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'farmingType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByFarmingTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'farmingType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasAirSpeedSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAirSpeedSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasAirSpeedSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAirSpeedSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasAmmoniaSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAmmoniaSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasAmmoniaSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasAmmoniaSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasCO2Sensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCO2Sensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasCO2SensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCO2Sensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasCoolingPad() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCoolingPad', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasCoolingPadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCoolingPad', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasHumiditySensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasHumiditySensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasHumiditySensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasHumiditySensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasPressureSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasPressureSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasPressureSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasPressureSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasTempSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTempSensor', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHasTempSensorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasTempSensor', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByHasVariableExhaustCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasVariableExhaustCapacity', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByHasVariableExhaustCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasVariableExhaustCapacity', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterCapacityBTU() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCapacityBTU', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterCapacityBTUDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCapacityBTU', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterType', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHeaterTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heaterType', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByHumiditySensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByHumiditySensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByHumiditySensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByHumiditySensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humiditySensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByInsulationLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insulationLevel', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByInsulationLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insulationLevel', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByPressureSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByPressureSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByPressureSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByPressureSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressureSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByRoofMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roofMaterial', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByRoofMaterialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roofMaterial', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByTempSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByTempSensorCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByTempSensorPositions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorPositions', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByTempSensorPositionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tempSensorPositions', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWallMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wallMaterial', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWallMaterialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wallMaterial', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowCount', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowCount', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowDistribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowDistribution', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy>
      thenByWindowDistributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowDistribution', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowSillHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowSillHeight', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowSillHeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowSillHeight', Sort.desc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowWidth', Sort.asc);
    });
  }

  QueryBuilder<BarnData, BarnData, QAfterSortBy> thenByWindowWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'windowWidth', Sort.desc);
    });
  }
}

extension BarnDataQueryWhereDistinct
    on QueryBuilder<BarnData, BarnData, QDistinct> {
  QueryBuilder<BarnData, BarnData, QDistinct> distinctByAirSpeedSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'airSpeedSensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByAirSpeedSensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'airSpeedSensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByAmmoniaSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ammoniaSensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByAmmoniaSensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ammoniaSensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByBarnHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'barnHeight');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByBarnLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'barnLength');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByBarnType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'barnType');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByBarnWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'barnWidth');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct>
      distinctByCirculationFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'circulationFanCapacity');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCirculationFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'circulationFanCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCirculationFanPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'circulationFanPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCo2SensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'co2SensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCo2SensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'co2SensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCoolingPadHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coolingPadHeight');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCoolingPadLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coolingPadLength');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCoolingPadPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coolingPadPlacement');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCoolingPadThickness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coolingPadThickness');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByExhaustCapacities(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exhaustCapacities',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByExhaustFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exhaustFanCapacity');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByExhaustFanCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exhaustFanCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByExhaustFanEfficiency() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'exhaustFanEfficiency');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByFanPlacement() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fanPlacement');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByFarmingType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'farmingType');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasAirSpeedSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasAirSpeedSensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasAmmoniaSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasAmmoniaSensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasCO2Sensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasCO2Sensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasCoolingPad() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasCoolingPad');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasHumiditySensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasHumiditySensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasPressureSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasPressureSensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHasTempSensor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasTempSensor');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct>
      distinctByHasVariableExhaustCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasVariableExhaustCapacity');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHeaterCapacityBTU() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'heaterCapacityBTU');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHeaterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'heaterCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHeaterPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'heaterPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHeaterType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'heaterType');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHumiditySensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'humiditySensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByHumiditySensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'humiditySensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByInsulationLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'insulationLevel');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByPressureSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pressureSensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByPressureSensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pressureSensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByRoofMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roofMaterial');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByTempSensorCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tempSensorCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByTempSensorPositions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tempSensorPositions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWallMaterial() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'wallMaterial');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWindowCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'windowCount');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWindowDistribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'windowDistribution');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWindowHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'windowHeight');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWindowSillHeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'windowSillHeight');
    });
  }

  QueryBuilder<BarnData, BarnData, QDistinct> distinctByWindowWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'windowWidth');
    });
  }
}

extension BarnDataQueryProperty
    on QueryBuilder<BarnData, BarnData, QQueryProperty> {
  QueryBuilder<BarnData, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> airSpeedSensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'airSpeedSensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      airSpeedSensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'airSpeedSensorPositions');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> ammoniaSensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ammoniaSensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      ammoniaSensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ammoniaSensorPositions');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> barnHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'barnHeight');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> barnLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'barnLength');
    });
  }

  QueryBuilder<BarnData, BarnType, QQueryOperations> barnTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'barnType');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> barnWidthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'barnWidth');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations>
      circulationFanCapacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'circulationFanCapacity');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> circulationFanCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'circulationFanCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      circulationFanPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'circulationFanPositions');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> co2SensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'co2SensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      co2SensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'co2SensorPositions');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> coolingPadHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coolingPadHeight');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> coolingPadLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coolingPadLength');
    });
  }

  QueryBuilder<BarnData, CoolingPadPlacement, QQueryOperations>
      coolingPadPlacementProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coolingPadPlacement');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations>
      coolingPadThicknessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coolingPadThickness');
    });
  }

  QueryBuilder<BarnData, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations> exhaustCapacitiesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exhaustCapacities');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations>
      exhaustFanCapacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exhaustFanCapacity');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> exhaustFanCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exhaustFanCount');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations>
      exhaustFanEfficiencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'exhaustFanEfficiency');
    });
  }

  QueryBuilder<BarnData, FanPlacement, QQueryOperations>
      fanPlacementProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fanPlacement');
    });
  }

  QueryBuilder<BarnData, FarmingType, QQueryOperations> farmingTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'farmingType');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasAirSpeedSensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasAirSpeedSensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasAmmoniaSensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasAmmoniaSensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasCO2SensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasCO2Sensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasCoolingPadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasCoolingPad');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasHumiditySensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasHumiditySensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasPressureSensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasPressureSensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations> hasTempSensorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasTempSensor');
    });
  }

  QueryBuilder<BarnData, bool, QQueryOperations>
      hasVariableExhaustCapacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasVariableExhaustCapacity');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> heaterCapacityBTUProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'heaterCapacityBTU');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> heaterCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'heaterCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations> heaterPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'heaterPositions');
    });
  }

  QueryBuilder<BarnData, HeaterType, QQueryOperations> heaterTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'heaterType');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> humiditySensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'humiditySensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      humiditySensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'humiditySensorPositions');
    });
  }

  QueryBuilder<BarnData, InsulationLevel, QQueryOperations>
      insulationLevelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'insulationLevel');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<BarnData, String?, QQueryOperations> notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> pressureSensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pressureSensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      pressureSensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pressureSensorPositions');
    });
  }

  QueryBuilder<BarnData, RoofMaterial, QQueryOperations>
      roofMaterialProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roofMaterial');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> tempSensorCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tempSensorCount');
    });
  }

  QueryBuilder<BarnData, String, QQueryOperations>
      tempSensorPositionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tempSensorPositions');
    });
  }

  QueryBuilder<BarnData, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<BarnData, WallMaterial, QQueryOperations>
      wallMaterialProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'wallMaterial');
    });
  }

  QueryBuilder<BarnData, int, QQueryOperations> windowCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'windowCount');
    });
  }

  QueryBuilder<BarnData, WindowDistribution, QQueryOperations>
      windowDistributionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'windowDistribution');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> windowHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'windowHeight');
    });
  }

  QueryBuilder<BarnData, double?, QQueryOperations> windowSillHeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'windowSillHeight');
    });
  }

  QueryBuilder<BarnData, double, QQueryOperations> windowWidthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'windowWidth');
    });
  }
}
