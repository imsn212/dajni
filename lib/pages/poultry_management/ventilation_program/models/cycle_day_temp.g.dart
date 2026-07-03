// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle_day_temp.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCycleDayTempCollection on Isar {
  IsarCollection<CycleDayTemp> get cycleDayTemps => this.collection();
}

const CycleDayTempSchema = CollectionSchema(
  name: r'CycleDayTemp',
  id: -6916142018021789181,
  properties: {
    r'actualDutyPercentDay': PropertySchema(
      id: 0,
      name: r'actualDutyPercentDay',
      type: IsarType.double,
    ),
    r'actualDutyPercentNight': PropertySchema(
      id: 1,
      name: r'actualDutyPercentNight',
      type: IsarType.double,
    ),
    r'actualExhaustsRunningDay': PropertySchema(
      id: 2,
      name: r'actualExhaustsRunningDay',
      type: IsarType.long,
    ),
    r'actualExhaustsRunningNight': PropertySchema(
      id: 3,
      name: r'actualExhaustsRunningNight',
      type: IsarType.long,
    ),
    r'actualHumidityReadings': PropertySchema(
      id: 4,
      name: r'actualHumidityReadings',
      type: IsarType.string,
    ),
    r'actualTempReadings': PropertySchema(
      id: 5,
      name: r'actualTempReadings',
      type: IsarType.string,
    ),
    r'averageWeightGrams': PropertySchema(
      id: 6,
      name: r'averageWeightGrams',
      type: IsarType.double,
    ),
    r'cycleDay': PropertySchema(
      id: 7,
      name: r'cycleDay',
      type: IsarType.long,
    ),
    r'cycleId': PropertySchema(
      id: 8,
      name: r'cycleId',
      type: IsarType.long,
    ),
    r'dayNumber': PropertySchema(
      id: 9,
      name: r'dayNumber',
      type: IsarType.long,
    ),
    r'enteredAt': PropertySchema(
      id: 10,
      name: r'enteredAt',
      type: IsarType.dateTime,
    ),
    r'humidity': PropertySchema(
      id: 11,
      name: r'humidity',
      type: IsarType.double,
    ),
    r'maxOutsideTemp': PropertySchema(
      id: 12,
      name: r'maxOutsideTemp',
      type: IsarType.double,
    ),
    r'minOutsideTemp': PropertySchema(
      id: 13,
      name: r'minOutsideTemp',
      type: IsarType.double,
    ),
    r'notes': PropertySchema(
      id: 14,
      name: r'notes',
      type: IsarType.string,
    )
  },
  estimateSize: _cycleDayTempEstimateSize,
  serialize: _cycleDayTempSerialize,
  deserialize: _cycleDayTempDeserialize,
  deserializeProp: _cycleDayTempDeserializeProp,
  idName: r'id',
  indexes: {
    r'cycleId': IndexSchema(
      id: 7711571497264846488,
      name: r'cycleId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'cycleId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'cycleDay_dayNumber': IndexSchema(
      id: -8100023998897848017,
      name: r'cycleDay_dayNumber',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'cycleDay',
          type: IndexType.value,
          caseSensitive: false,
        ),
        IndexPropertySchema(
          name: r'dayNumber',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _cycleDayTempGetId,
  getLinks: _cycleDayTempGetLinks,
  attach: _cycleDayTempAttach,
  version: '3.1.0+1',
);

int _cycleDayTempEstimateSize(
  CycleDayTemp object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.actualHumidityReadings.length * 3;
  bytesCount += 3 + object.actualTempReadings.length * 3;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _cycleDayTempSerialize(
  CycleDayTemp object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.actualDutyPercentDay);
  writer.writeDouble(offsets[1], object.actualDutyPercentNight);
  writer.writeLong(offsets[2], object.actualExhaustsRunningDay);
  writer.writeLong(offsets[3], object.actualExhaustsRunningNight);
  writer.writeString(offsets[4], object.actualHumidityReadings);
  writer.writeString(offsets[5], object.actualTempReadings);
  writer.writeDouble(offsets[6], object.averageWeightGrams);
  writer.writeLong(offsets[7], object.cycleDay);
  writer.writeLong(offsets[8], object.cycleId);
  writer.writeLong(offsets[9], object.dayNumber);
  writer.writeDateTime(offsets[10], object.enteredAt);
  writer.writeDouble(offsets[11], object.humidity);
  writer.writeDouble(offsets[12], object.maxOutsideTemp);
  writer.writeDouble(offsets[13], object.minOutsideTemp);
  writer.writeString(offsets[14], object.notes);
}

CycleDayTemp _cycleDayTempDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CycleDayTemp();
  object.actualDutyPercentDay = reader.readDouble(offsets[0]);
  object.actualDutyPercentNight = reader.readDouble(offsets[1]);
  object.actualExhaustsRunningDay = reader.readLong(offsets[2]);
  object.actualExhaustsRunningNight = reader.readLong(offsets[3]);
  object.actualHumidityReadings = reader.readString(offsets[4]);
  object.actualTempReadings = reader.readString(offsets[5]);
  object.averageWeightGrams = reader.readDoubleOrNull(offsets[6]);
  object.cycleId = reader.readLong(offsets[8]);
  object.dayNumber = reader.readLong(offsets[9]);
  object.enteredAt = reader.readDateTime(offsets[10]);
  object.humidity = reader.readDouble(offsets[11]);
  object.id = id;
  object.maxOutsideTemp = reader.readDouble(offsets[12]);
  object.minOutsideTemp = reader.readDouble(offsets[13]);
  object.notes = reader.readStringOrNull(offsets[14]);
  return object;
}

P _cycleDayTempDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readLong(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readDateTime(offset)) as P;
    case 11:
      return (reader.readDouble(offset)) as P;
    case 12:
      return (reader.readDouble(offset)) as P;
    case 13:
      return (reader.readDouble(offset)) as P;
    case 14:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cycleDayTempGetId(CycleDayTemp object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cycleDayTempGetLinks(CycleDayTemp object) {
  return [];
}

void _cycleDayTempAttach(
    IsarCollection<dynamic> col, Id id, CycleDayTemp object) {
  object.id = id;
}

extension CycleDayTempQueryWhereSort
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QWhere> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhere> anyCycleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'cycleId'),
      );
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhere> anyCycleDayDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'cycleDay_dayNumber'),
      );
    });
  }
}

extension CycleDayTempQueryWhere
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QWhereClause> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> idBetween(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> cycleIdEqualTo(
      int cycleId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cycleId',
        value: [cycleId],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> cycleIdNotEqualTo(
      int cycleId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleId',
              lower: [],
              upper: [cycleId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleId',
              lower: [cycleId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleId',
              lower: [cycleId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleId',
              lower: [],
              upper: [cycleId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleIdGreaterThan(
    int cycleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleId',
        lower: [cycleId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> cycleIdLessThan(
    int cycleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleId',
        lower: [],
        upper: [cycleId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause> cycleIdBetween(
    int lowerCycleId,
    int upperCycleId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleId',
        lower: [lowerCycleId],
        includeLower: includeLower,
        upper: [upperCycleId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayEqualToAnyDayNumber(int cycleDay) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cycleDay_dayNumber',
        value: [cycleDay],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayNotEqualToAnyDayNumber(int cycleDay) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [],
              upper: [cycleDay],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [],
              upper: [cycleDay],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayGreaterThanAnyDayNumber(
    int cycleDay, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [cycleDay],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayLessThanAnyDayNumber(
    int cycleDay, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [],
        upper: [cycleDay],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayBetweenAnyDayNumber(
    int lowerCycleDay,
    int upperCycleDay, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [lowerCycleDay],
        includeLower: includeLower,
        upper: [upperCycleDay],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayDayNumberEqualTo(int cycleDay, int dayNumber) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cycleDay_dayNumber',
        value: [cycleDay, dayNumber],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayEqualToDayNumberNotEqualTo(int cycleDay, int dayNumber) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay],
              upper: [cycleDay, dayNumber],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay, dayNumber],
              includeLower: false,
              upper: [cycleDay],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay, dayNumber],
              includeLower: false,
              upper: [cycleDay],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cycleDay_dayNumber',
              lower: [cycleDay],
              upper: [cycleDay, dayNumber],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayEqualToDayNumberGreaterThan(
    int cycleDay,
    int dayNumber, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [cycleDay, dayNumber],
        includeLower: include,
        upper: [cycleDay],
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayEqualToDayNumberLessThan(
    int cycleDay,
    int dayNumber, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [cycleDay],
        upper: [cycleDay, dayNumber],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterWhereClause>
      cycleDayEqualToDayNumberBetween(
    int cycleDay,
    int lowerDayNumber,
    int upperDayNumber, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cycleDay_dayNumber',
        lower: [cycleDay, lowerDayNumber],
        includeLower: includeLower,
        upper: [cycleDay, upperDayNumber],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension CycleDayTempQueryFilter
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QFilterCondition> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentDayEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualDutyPercentDay',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentDayGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualDutyPercentDay',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentDayLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualDutyPercentDay',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentDayBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualDutyPercentDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentNightEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualDutyPercentNight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentNightGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualDutyPercentNight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentNightLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualDutyPercentNight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualDutyPercentNightBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualDutyPercentNight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningDayEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualExhaustsRunningDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningDayGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualExhaustsRunningDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningDayLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualExhaustsRunningDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningDayBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualExhaustsRunningDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningNightEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualExhaustsRunningNight',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningNightGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualExhaustsRunningNight',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningNightLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualExhaustsRunningNight',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualExhaustsRunningNightBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualExhaustsRunningNight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualHumidityReadings',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'actualHumidityReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'actualHumidityReadings',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualHumidityReadings',
        value: '',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualHumidityReadingsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'actualHumidityReadings',
        value: '',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualTempReadings',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'actualTempReadings',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'actualTempReadings',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualTempReadings',
        value: '',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      actualTempReadingsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'actualTempReadings',
        value: '',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'averageWeightGrams',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'averageWeightGrams',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'averageWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'averageWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'averageWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      averageWeightGramsBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'averageWeightGrams',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleDayEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cycleDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleDayGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cycleDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleDayLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cycleDay',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleDayBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cycleDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cycleId',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cycleId',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cycleId',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      cycleIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cycleId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      dayNumberEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      dayNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      dayNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      dayNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dayNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      enteredAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'enteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      enteredAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'enteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      enteredAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'enteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      enteredAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'enteredAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      humidityEqualTo(
    double value, {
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      humidityGreaterThan(
    double value, {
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      humidityLessThan(
    double value, {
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      humidityBetween(
    double lower,
    double upper, {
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> idBetween(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      maxOutsideTempEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'maxOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      maxOutsideTempGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'maxOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      maxOutsideTempLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'maxOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      maxOutsideTempBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'maxOutsideTemp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      minOutsideTempEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'minOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      minOutsideTempGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'minOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      minOutsideTempLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'minOutsideTemp',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      minOutsideTempBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'minOutsideTemp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesEqualTo(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesLessThan(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesBetween(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesEndsWith(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesContains(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition> notesMatches(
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

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterFilterCondition>
      notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }
}

extension CycleDayTempQueryObject
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QFilterCondition> {}

extension CycleDayTempQueryLinks
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QFilterCondition> {}

extension CycleDayTempQuerySortBy
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QSortBy> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualDutyPercentDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualDutyPercentDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualDutyPercentNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentNight', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualDutyPercentNightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentNight', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualExhaustsRunningDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualExhaustsRunningDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualExhaustsRunningNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningNight', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualExhaustsRunningNightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningNight', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualHumidityReadings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualHumidityReadings', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualHumidityReadingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualHumidityReadings', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualTempReadings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualTempReadings', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByActualTempReadingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualTempReadings', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByAverageWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeightGrams', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByAverageWeightGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeightGrams', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByCycleDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByCycleDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByCycleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleId', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByCycleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleId', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByEnteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enteredAt', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByEnteredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enteredAt', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByHumidityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByMaxOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxOutsideTemp', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByMaxOutsideTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxOutsideTemp', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByMinOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minOutsideTemp', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      sortByMinOutsideTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minOutsideTemp', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }
}

extension CycleDayTempQuerySortThenBy
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QSortThenBy> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualDutyPercentDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualDutyPercentDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualDutyPercentNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentNight', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualDutyPercentNightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualDutyPercentNight', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualExhaustsRunningDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualExhaustsRunningDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualExhaustsRunningNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningNight', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualExhaustsRunningNightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualExhaustsRunningNight', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualHumidityReadings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualHumidityReadings', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualHumidityReadingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualHumidityReadings', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualTempReadings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualTempReadings', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByActualTempReadingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualTempReadings', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByAverageWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeightGrams', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByAverageWeightGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageWeightGrams', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByCycleDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDay', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByCycleDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDay', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByCycleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleId', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByCycleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleId', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByEnteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enteredAt', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByEnteredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enteredAt', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByHumidityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'humidity', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByMaxOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxOutsideTemp', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByMaxOutsideTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxOutsideTemp', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByMinOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minOutsideTemp', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy>
      thenByMinOutsideTempDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minOutsideTemp', Sort.desc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QAfterSortBy> thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }
}

extension CycleDayTempQueryWhereDistinct
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> {
  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualDutyPercentDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualDutyPercentDay');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualDutyPercentNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualDutyPercentNight');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualExhaustsRunningDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualExhaustsRunningDay');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualExhaustsRunningNight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualExhaustsRunningNight');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualHumidityReadings({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualHumidityReadings',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByActualTempReadings({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualTempReadings',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByAverageWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'averageWeightGrams');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByCycleDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cycleDay');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByCycleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cycleId');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dayNumber');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByEnteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enteredAt');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByHumidity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'humidity');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByMaxOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'maxOutsideTemp');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct>
      distinctByMinOutsideTemp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'minOutsideTemp');
    });
  }

  QueryBuilder<CycleDayTemp, CycleDayTemp, QDistinct> distinctByNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }
}

extension CycleDayTempQueryProperty
    on QueryBuilder<CycleDayTemp, CycleDayTemp, QQueryProperty> {
  QueryBuilder<CycleDayTemp, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CycleDayTemp, double, QQueryOperations>
      actualDutyPercentDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualDutyPercentDay');
    });
  }

  QueryBuilder<CycleDayTemp, double, QQueryOperations>
      actualDutyPercentNightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualDutyPercentNight');
    });
  }

  QueryBuilder<CycleDayTemp, int, QQueryOperations>
      actualExhaustsRunningDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualExhaustsRunningDay');
    });
  }

  QueryBuilder<CycleDayTemp, int, QQueryOperations>
      actualExhaustsRunningNightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualExhaustsRunningNight');
    });
  }

  QueryBuilder<CycleDayTemp, String, QQueryOperations>
      actualHumidityReadingsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualHumidityReadings');
    });
  }

  QueryBuilder<CycleDayTemp, String, QQueryOperations>
      actualTempReadingsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualTempReadings');
    });
  }

  QueryBuilder<CycleDayTemp, double?, QQueryOperations>
      averageWeightGramsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'averageWeightGrams');
    });
  }

  QueryBuilder<CycleDayTemp, int, QQueryOperations> cycleDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cycleDay');
    });
  }

  QueryBuilder<CycleDayTemp, int, QQueryOperations> cycleIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cycleId');
    });
  }

  QueryBuilder<CycleDayTemp, int, QQueryOperations> dayNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dayNumber');
    });
  }

  QueryBuilder<CycleDayTemp, DateTime, QQueryOperations> enteredAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enteredAt');
    });
  }

  QueryBuilder<CycleDayTemp, double, QQueryOperations> humidityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'humidity');
    });
  }

  QueryBuilder<CycleDayTemp, double, QQueryOperations>
      maxOutsideTempProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'maxOutsideTemp');
    });
  }

  QueryBuilder<CycleDayTemp, double, QQueryOperations>
      minOutsideTempProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'minOutsideTemp');
    });
  }

  QueryBuilder<CycleDayTemp, String?, QQueryOperations> notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }
}
