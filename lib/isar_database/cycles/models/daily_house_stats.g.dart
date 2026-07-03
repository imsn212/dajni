// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_house_stats.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDailyHouseStatsCollection on Isar {
  IsarCollection<DailyHouseStats> get dailyHouseStats => this.collection();
}

const DailyHouseStatsSchema = CollectionSchema(
  name: r'DailyHouseStats',
  id: 1629452335771275667,
  properties: {
    r'averageWeight': PropertySchema(
      id: 0,
      name: r'averageWeight',
      type: IsarType.double,
    ),
    r'date': PropertySchema(
      id: 1,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'eveningMortality': PropertySchema(
      id: 2,
      name: r'eveningMortality',
      type: IsarType.long,
    ),
    r'fanCapacity': PropertySchema(
      id: 3,
      name: r'fanCapacity',
      type: IsarType.double,
    ),
    r'fansCount': PropertySchema(
      id: 4,
      name: r'fansCount',
      type: IsarType.long,
    ),
    r'feedFinisher': PropertySchema(
      id: 5,
      name: r'feedFinisher',
      type: IsarType.double,
    ),
    r'feedGrower': PropertySchema(
      id: 6,
      name: r'feedGrower',
      type: IsarType.double,
    ),
    r'feedIntake': PropertySchema(
      id: 7,
      name: r'feedIntake',
      type: IsarType.double,
    ),
    r'feedSource': PropertySchema(
      id: 8,
      name: r'feedSource',
      type: IsarType.string,
    ),
    r'feedStarter': PropertySchema(
      id: 9,
      name: r'feedStarter',
      type: IsarType.double,
    ),
    r'houseNumber': PropertySchema(
      id: 10,
      name: r'houseNumber',
      type: IsarType.long,
    ),
    r'humidity': PropertySchema(
      id: 11,
      name: r'humidity',
      type: IsarType.double,
    ),
    r'maxTemp': PropertySchema(
      id: 12,
      name: r'maxTemp',
      type: IsarType.double,
    ),
    r'medications': PropertySchema(
      id: 13,
      name: r'medications',
      type: IsarType.string,
    ),
    r'minTemp': PropertySchema(
      id: 14,
      name: r'minTemp',
      type: IsarType.double,
    ),
    r'morningMortality': PropertySchema(
      id: 15,
      name: r'morningMortality',
      type: IsarType.long,
    ),
    r'mortality': PropertySchema(
      id: 16,
      name: r'mortality',
      type: IsarType.long,
    ),
    r'mortalityType': PropertySchema(
      id: 17,
      name: r'mortalityType',
      type: IsarType.string,
    ),
    r'notes': PropertySchema(
      id: 18,
      name: r'notes',
      type: IsarType.string,
    ),
    r'pressure': PropertySchema(
      id: 19,
      name: r'pressure',
      type: IsarType.double,
    ),
    r'temp': PropertySchema(
      id: 20,
      name: r'temp',
      type: IsarType.double,
    ),
    r'timerCycleSeconds': PropertySchema(
      id: 21,
      name: r'timerCycleSeconds',
      type: IsarType.long,
    ),
    r'timerFansCount': PropertySchema(
      id: 22,
      name: r'timerFansCount',
      type: IsarType.long,
    ),
    r'timerOnSeconds': PropertySchema(
      id: 23,
      name: r'timerOnSeconds',
      type: IsarType.long,
    ),
    r'waterConsumption': PropertySchema(
      id: 24,
      name: r'waterConsumption',
      type: IsarType.double,
    ),
    r'weightDetails': PropertySchema(
      id: 25,
      name: r'weightDetails',
      type: IsarType.string,
    )
  },
  estimateSize: _dailyHouseStatsEstimateSize,
  serialize: _dailyHouseStatsSerialize,
  deserialize: _dailyHouseStatsDeserialize,
  deserializeProp: _dailyHouseStatsDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'cycleDay': LinkSchema(
      id: 6870656238519354012,
      name: r'cycleDay',
      target: r'CycleDay',
      single: true,
    )
  },
  embeddedSchemas: {},
  getId: _dailyHouseStatsGetId,
  getLinks: _dailyHouseStatsGetLinks,
  attach: _dailyHouseStatsAttach,
  version: '3.1.0+1',
);

int _dailyHouseStatsEstimateSize(
  DailyHouseStats object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.feedSource;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.medications;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.mortalityType;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.weightDetails;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _dailyHouseStatsSerialize(
  DailyHouseStats object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.averageWeight);
  writer.writeDateTime(offsets[1], object.date);
  writer.writeLong(offsets[2], object.eveningMortality);
  writer.writeDouble(offsets[3], object.fanCapacity);
  writer.writeLong(offsets[4], object.fansCount);
  writer.writeDouble(offsets[5], object.feedFinisher);
  writer.writeDouble(offsets[6], object.feedGrower);
  writer.writeDouble(offsets[7], object.feedIntake);
  writer.writeString(offsets[8], object.feedSource);
  writer.writeDouble(offsets[9], object.feedStarter);
  writer.writeLong(offsets[10], object.houseNumber);
  writer.writeDouble(offsets[11], object.humidity);
  writer.writeDouble(offsets[12], object.maxTemp);
  writer.writeString(offsets[13], object.medications);
  writer.writeDouble(offsets[14], object.minTemp);
  writer.writeLong(offsets[15], object.morningMortality);
  writer.writeLong(offsets[16], object.mortality);
  writer.writeString(offsets[17], object.mortalityType);
  writer.writeString(offsets[18], object.notes);
  writer.writeDouble(offsets[19], object.pressure);
  writer.writeDouble(offsets[20], object.temp);
  writer.writeLong(offsets[21], object.timerCycleSeconds);
  writer.writeLong(offsets[22], object.timerFansCount);
  writer.writeLong(offsets[23], object.timerOnSeconds);
  writer.writeDouble(offsets[24], object.waterConsumption);
  writer.writeString(offsets[25], object.weightDetails);
}

DailyHouseStats _dailyHouseStatsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DailyHouseStats(
    averageWeight: reader.readDoubleOrNull(offsets[0]),
    date: reader.readDateTime(offsets[1]),
    eveningMortality: reader.readLongOrNull(offsets[2]),
    fanCapacity: reader.readDoubleOrNull(offsets[3]),
    fansCount: reader.readLongOrNull(offsets[4]),
    feedFinisher: reader.readDoubleOrNull(offsets[5]),
    feedGrower: reader.readDoubleOrNull(offsets[6]),
    feedIntake: reader.readDoubleOrNull(offsets[7]) ?? 0.0,
    feedSource: reader.readStringOrNull(offsets[8]),
    feedStarter: reader.readDoubleOrNull(offsets[9]),
    houseNumber: reader.readLong(offsets[10]),
    humidity: reader.readDoubleOrNull(offsets[11]),
    id: id,
    maxTemp: reader.readDoubleOrNull(offsets[12]),
    medications: reader.readStringOrNull(offsets[13]),
    minTemp: reader.readDoubleOrNull(offsets[14]),
    morningMortality: reader.readLongOrNull(offsets[15]),
    mortality: reader.readLongOrNull(offsets[16]) ?? 0,
    mortalityType: reader.readStringOrNull(offsets[17]),
    notes: reader.readStringOrNull(offsets[18]),
    pressure: reader.readDoubleOrNull(offsets[19]),
    temp: reader.readDoubleOrNull(offsets[20]),
    timerCycleSeconds: reader.readLongOrNull(offsets[21]),
    timerFansCount: reader.readLongOrNull(offsets[22]),
    timerOnSeconds: reader.readLongOrNull(offsets[23]),
    waterConsumption: reader.readDoubleOrNull(offsets[24]),
    weightDetails: reader.readStringOrNull(offsets[25]),
  );
  return object;
}

P _dailyHouseStatsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDoubleOrNull(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readDoubleOrNull(offset) ?? 0.0) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readDoubleOrNull(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readDoubleOrNull(offset)) as P;
    case 12:
      return (reader.readDoubleOrNull(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readDoubleOrNull(offset)) as P;
    case 15:
      return (reader.readLongOrNull(offset)) as P;
    case 16:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 17:
      return (reader.readStringOrNull(offset)) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readDoubleOrNull(offset)) as P;
    case 20:
      return (reader.readDoubleOrNull(offset)) as P;
    case 21:
      return (reader.readLongOrNull(offset)) as P;
    case 22:
      return (reader.readLongOrNull(offset)) as P;
    case 23:
      return (reader.readLongOrNull(offset)) as P;
    case 24:
      return (reader.readDoubleOrNull(offset)) as P;
    case 25:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _dailyHouseStatsGetId(DailyHouseStats object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _dailyHouseStatsGetLinks(DailyHouseStats object) {
  return [object.cycleDay];
}

void _dailyHouseStatsAttach(
    IsarCollection<dynamic> col, Id id, DailyHouseStats object) {
  object.id = id;
  object.cycleDay.attach(col, col.isar.collection<CycleDay>(), r'cycleDay', id);
}

extension DailyHouseStatsQueryWhereSort
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QWhere> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DailyHouseStatsQueryWhere
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QWhereClause> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterWhereClause> idBetween(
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

extension DailyHouseStatsQueryFilter
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QFilterCondition> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'averageWeight',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'averageWeight',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'averageWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'averageWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'averageWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      averageWeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'averageWeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      dateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      dateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'eveningMortality',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'eveningMortality',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'eveningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'eveningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'eveningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      eveningMortalityBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'eveningMortality',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'fanCapacity',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'fanCapacity',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fanCapacity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fanCapacityBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fanCapacity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'fansCount',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'fansCount',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      fansCountBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fansCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'feedFinisher',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'feedFinisher',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedFinisher',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedFinisher',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedFinisher',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedFinisherBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedFinisher',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'feedGrower',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'feedGrower',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedGrower',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedGrower',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedGrower',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedGrowerBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedGrower',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedIntakeEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedIntakeGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedIntakeLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedIntakeBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedIntake',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'feedSource',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'feedSource',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedSource',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'feedSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'feedSource',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedSource',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedSourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'feedSource',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'feedStarter',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'feedStarter',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedStarter',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedStarter',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedStarter',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      feedStarterBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedStarter',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      houseNumberEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'houseNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      houseNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'houseNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      houseNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'houseNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      houseNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'houseNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'humidity',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'humidity',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'humidity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'humidity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'humidity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      humidityBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'humidity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'maxTemp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'maxTemp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'maxTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'maxTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'maxTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      maxTempBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'maxTemp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'medications',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'medications',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'medications',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'medications',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'medications',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      medicationsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'medications',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'minTemp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'minTemp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'minTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'minTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'minTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      minTempBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'minTemp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'morningMortality',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'morningMortality',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'morningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'morningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'morningMortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      morningMortalityBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'morningMortality',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mortality',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mortality',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'mortalityType',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'mortalityType',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mortalityType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mortalityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mortalityType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mortalityType',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      mortalityTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mortalityType',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesEqualTo(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesGreaterThan(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesLessThan(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesBetween(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesStartsWith(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesEndsWith(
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

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'pressure',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'pressure',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pressure',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'pressure',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'pressure',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      pressureBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'pressure',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'temp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'temp',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'temp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'temp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'temp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      tempBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'temp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'timerCycleSeconds',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'timerCycleSeconds',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timerCycleSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timerCycleSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timerCycleSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerCycleSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timerCycleSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'timerFansCount',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'timerFansCount',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timerFansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timerFansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timerFansCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerFansCountBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timerFansCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'timerOnSeconds',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'timerOnSeconds',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timerOnSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timerOnSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timerOnSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      timerOnSecondsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timerOnSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'waterConsumption',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'waterConsumption',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'waterConsumption',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'waterConsumption',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'waterConsumption',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      waterConsumptionBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'waterConsumption',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weightDetails',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weightDetails',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weightDetails',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'weightDetails',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'weightDetails',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weightDetails',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      weightDetailsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'weightDetails',
        value: '',
      ));
    });
  }
}

extension DailyHouseStatsQueryObject
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QFilterCondition> {}

extension DailyHouseStatsQueryLinks
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QFilterCondition> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      cycleDay(FilterQuery<CycleDay> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'cycleDay');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterFilterCondition>
      cycleDayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'cycleDay', 0, true, 0, true);
    });
  }
}

extension DailyHouseStatsQuerySortBy
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QSortBy> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByAverageWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeight', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByAverageWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeight', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByEveningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eveningMortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByEveningMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eveningMortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanCapacity', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanCapacity', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fansCount', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFansCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fansCount', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedFinisher() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedFinisher', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedFinisherDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedFinisher', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedGrower() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedGrower', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedGrowerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedGrower', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedIntake', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedIntakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedIntake', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedSource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedSource', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedSourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedSource', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedStarter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedStarter', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByFeedStarterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedStarter', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByHouseNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseNumber', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByHouseNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseNumber', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByHumidityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> sortByMaxTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxTemp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMaxTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxTemp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMedications() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'medications', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMedicationsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'medications', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> sortByMinTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minTemp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMinTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minTemp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMorningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morningMortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMorningMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morningMortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMortalityType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortalityType', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByMortalityTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortalityType', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByPressure() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressure', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByPressureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressure', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> sortByTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'temp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'temp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerCycleSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerCycleSeconds', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerCycleSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerCycleSeconds', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerFansCount', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerFansCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerFansCount', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerOnSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerOnSeconds', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByTimerOnSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerOnSeconds', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByWaterConsumption() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterConsumption', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByWaterConsumptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterConsumption', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByWeightDetails() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightDetails', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      sortByWeightDetailsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightDetails', Sort.desc);
    });
  }
}

extension DailyHouseStatsQuerySortThenBy
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QSortThenBy> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByAverageWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeight', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByAverageWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeight', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByEveningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eveningMortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByEveningMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eveningMortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanCapacity', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFanCapacityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fanCapacity', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fansCount', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFansCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fansCount', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedFinisher() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedFinisher', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedFinisherDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedFinisher', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedGrower() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedGrower', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedGrowerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedGrower', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedIntake', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedIntakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedIntake', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedSource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedSource', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedSourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedSource', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedStarter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedStarter', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByFeedStarterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedStarter', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByHouseNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseNumber', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByHouseNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseNumber', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByHumidityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByMaxTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxTemp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMaxTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxTemp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMedications() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'medications', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMedicationsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'medications', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByMinTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minTemp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMinTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minTemp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMorningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morningMortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMorningMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morningMortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortality', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMortalityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortality', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMortalityType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortalityType', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByMortalityTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mortalityType', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByPressure() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressure', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByPressureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pressure', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy> thenByTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'temp', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'temp', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerCycleSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerCycleSeconds', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerCycleSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerCycleSeconds', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerFansCount', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerFansCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerFansCount', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerOnSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerOnSeconds', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByTimerOnSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timerOnSeconds', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByWaterConsumption() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterConsumption', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByWaterConsumptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterConsumption', Sort.desc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByWeightDetails() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightDetails', Sort.asc);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QAfterSortBy>
      thenByWeightDetailsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightDetails', Sort.desc);
    });
  }
}

extension DailyHouseStatsQueryWhereDistinct
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct> {
  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByAverageWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'averageWeight');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByEveningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'eveningMortality');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFanCapacity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fanCapacity');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fansCount');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFeedFinisher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedFinisher');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFeedGrower() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedGrower');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedIntake');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFeedSource({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedSource', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByFeedStarter() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedStarter');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByHouseNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'houseNumber');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'humidity');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMaxTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'maxTemp');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMedications({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'medications', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMinTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'minTemp');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMorningMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'morningMortality');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMortality() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mortality');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByMortalityType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mortalityType',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct> distinctByNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByPressure() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pressure');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct> distinctByTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'temp');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByTimerCycleSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timerCycleSeconds');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByTimerFansCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timerFansCount');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByTimerOnSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timerOnSeconds');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByWaterConsumption() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'waterConsumption');
    });
  }

  QueryBuilder<DailyHouseStats, DailyHouseStats, QDistinct>
      distinctByWeightDetails({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weightDetails',
          caseSensitive: caseSensitive);
    });
  }
}

extension DailyHouseStatsQueryProperty
    on QueryBuilder<DailyHouseStats, DailyHouseStats, QQueryProperty> {
  QueryBuilder<DailyHouseStats, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      averageWeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'averageWeight');
    });
  }

  QueryBuilder<DailyHouseStats, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations>
      eveningMortalityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'eveningMortality');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      fanCapacityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fanCapacity');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations> fansCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fansCount');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      feedFinisherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedFinisher');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      feedGrowerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedGrower');
    });
  }

  QueryBuilder<DailyHouseStats, double, QQueryOperations> feedIntakeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedIntake');
    });
  }

  QueryBuilder<DailyHouseStats, String?, QQueryOperations>
      feedSourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedSource');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      feedStarterProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedStarter');
    });
  }

  QueryBuilder<DailyHouseStats, int, QQueryOperations> houseNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'houseNumber');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations> humidityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'humidity');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations> maxTempProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'maxTemp');
    });
  }

  QueryBuilder<DailyHouseStats, String?, QQueryOperations>
      medicationsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'medications');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations> minTempProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'minTemp');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations>
      morningMortalityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'morningMortality');
    });
  }

  QueryBuilder<DailyHouseStats, int, QQueryOperations> mortalityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mortality');
    });
  }

  QueryBuilder<DailyHouseStats, String?, QQueryOperations>
      mortalityTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mortalityType');
    });
  }

  QueryBuilder<DailyHouseStats, String?, QQueryOperations> notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations> pressureProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pressure');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations> tempProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'temp');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations>
      timerCycleSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timerCycleSeconds');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations>
      timerFansCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timerFansCount');
    });
  }

  QueryBuilder<DailyHouseStats, int?, QQueryOperations>
      timerOnSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timerOnSeconds');
    });
  }

  QueryBuilder<DailyHouseStats, double?, QQueryOperations>
      waterConsumptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'waterConsumption');
    });
  }

  QueryBuilder<DailyHouseStats, String?, QQueryOperations>
      weightDetailsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weightDetails');
    });
  }
}
