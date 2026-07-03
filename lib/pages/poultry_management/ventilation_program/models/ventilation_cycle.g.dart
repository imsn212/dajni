// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ventilation_cycle.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetVentilationCycleCollection on Isar {
  IsarCollection<VentilationCycle> get ventilationCycles => this.collection();
}

const VentilationCycleSchema = CollectionSchema(
  name: r'VentilationCycle',
  id: -7330081940746035086,
  properties: {
    r'barnIds': PropertySchema(
      id: 0,
      name: r'barnIds',
      type: IsarType.string,
    ),
    r'birdCounts': PropertySchema(
      id: 1,
      name: r'birdCounts',
      type: IsarType.string,
    ),
    r'breedIndex': PropertySchema(
      id: 2,
      name: r'breedIndex',
      type: IsarType.long,
    ),
    r'broodingHeaterIds': PropertySchema(
      id: 3,
      name: r'broodingHeaterIds',
      type: IsarType.string,
    ),
    r'broodingSensorIds': PropertySchema(
      id: 4,
      name: r'broodingSensorIds',
      type: IsarType.string,
    ),
    r'broodingZoneDistanceFromDoor': PropertySchema(
      id: 5,
      name: r'broodingZoneDistanceFromDoor',
      type: IsarType.double,
    ),
    r'broodingZoneLength': PropertySchema(
      id: 6,
      name: r'broodingZoneLength',
      type: IsarType.double,
    ),
    r'createdAt': PropertySchema(
      id: 7,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'initialWeightGrams': PropertySchema(
      id: 8,
      name: r'initialWeightGrams',
      type: IsarType.double,
    ),
    r'isActive': PropertySchema(
      id: 9,
      name: r'isActive',
      type: IsarType.bool,
    ),
    r'startDate': PropertySchema(
      id: 10,
      name: r'startDate',
      type: IsarType.dateTime,
    ),
    r'totalDays': PropertySchema(
      id: 11,
      name: r'totalDays',
      type: IsarType.long,
    )
  },
  estimateSize: _ventilationCycleEstimateSize,
  serialize: _ventilationCycleSerialize,
  deserialize: _ventilationCycleDeserialize,
  deserializeProp: _ventilationCycleDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _ventilationCycleGetId,
  getLinks: _ventilationCycleGetLinks,
  attach: _ventilationCycleAttach,
  version: '3.1.0+1',
);

int _ventilationCycleEstimateSize(
  VentilationCycle object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.barnIds.length * 3;
  bytesCount += 3 + object.birdCounts.length * 3;
  bytesCount += 3 + object.broodingHeaterIds.length * 3;
  bytesCount += 3 + object.broodingSensorIds.length * 3;
  return bytesCount;
}

void _ventilationCycleSerialize(
  VentilationCycle object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.barnIds);
  writer.writeString(offsets[1], object.birdCounts);
  writer.writeLong(offsets[2], object.breedIndex);
  writer.writeString(offsets[3], object.broodingHeaterIds);
  writer.writeString(offsets[4], object.broodingSensorIds);
  writer.writeDouble(offsets[5], object.broodingZoneDistanceFromDoor);
  writer.writeDouble(offsets[6], object.broodingZoneLength);
  writer.writeDateTime(offsets[7], object.createdAt);
  writer.writeDouble(offsets[8], object.initialWeightGrams);
  writer.writeBool(offsets[9], object.isActive);
  writer.writeDateTime(offsets[10], object.startDate);
  writer.writeLong(offsets[11], object.totalDays);
}

VentilationCycle _ventilationCycleDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = VentilationCycle();
  object.barnIds = reader.readString(offsets[0]);
  object.birdCounts = reader.readString(offsets[1]);
  object.breedIndex = reader.readLong(offsets[2]);
  object.broodingHeaterIds = reader.readString(offsets[3]);
  object.broodingSensorIds = reader.readString(offsets[4]);
  object.broodingZoneDistanceFromDoor = reader.readDouble(offsets[5]);
  object.broodingZoneLength = reader.readDouble(offsets[6]);
  object.createdAt = reader.readDateTime(offsets[7]);
  object.id = id;
  object.initialWeightGrams = reader.readDouble(offsets[8]);
  object.isActive = reader.readBool(offsets[9]);
  object.startDate = reader.readDateTime(offsets[10]);
  object.totalDays = reader.readLong(offsets[11]);
  return object;
}

P _ventilationCycleDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readDouble(offset)) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readDateTime(offset)) as P;
    case 11:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _ventilationCycleGetId(VentilationCycle object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _ventilationCycleGetLinks(VentilationCycle object) {
  return [];
}

void _ventilationCycleAttach(
    IsarCollection<dynamic> col, Id id, VentilationCycle object) {
  object.id = id;
}

extension VentilationCycleQueryWhereSort
    on QueryBuilder<VentilationCycle, VentilationCycle, QWhere> {
  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension VentilationCycleQueryWhere
    on QueryBuilder<VentilationCycle, VentilationCycle, QWhereClause> {
  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhereClause>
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterWhereClause> idBetween(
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

extension VentilationCycleQueryFilter
    on QueryBuilder<VentilationCycle, VentilationCycle, QFilterCondition> {
  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'barnIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'barnIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'barnIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'barnIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      barnIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'barnIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'birdCounts',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'birdCounts',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'birdCounts',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'birdCounts',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      birdCountsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'birdCounts',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      breedIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'breedIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      breedIndexGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'breedIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      breedIndexLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'breedIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      breedIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'breedIndex',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'broodingHeaterIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'broodingHeaterIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'broodingHeaterIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingHeaterIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingHeaterIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'broodingHeaterIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'broodingSensorIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'broodingSensorIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'broodingSensorIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingSensorIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingSensorIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'broodingSensorIds',
        value: '',
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneDistanceFromDoorEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingZoneDistanceFromDoor',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneDistanceFromDoorGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'broodingZoneDistanceFromDoor',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneDistanceFromDoorLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'broodingZoneDistanceFromDoor',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneDistanceFromDoorBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'broodingZoneDistanceFromDoor',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneLengthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'broodingZoneLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneLengthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'broodingZoneLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneLengthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'broodingZoneLength',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      broodingZoneLengthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'broodingZoneLength',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      createdAtGreaterThan(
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      createdAtLessThan(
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      createdAtBetween(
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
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

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      initialWeightGramsEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'initialWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      initialWeightGramsGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'initialWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      initialWeightGramsLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'initialWeightGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      initialWeightGramsBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'initialWeightGrams',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      isActiveEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isActive',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      startDateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      startDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      startDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      startDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      totalDaysEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalDays',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      totalDaysGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalDays',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      totalDaysLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalDays',
        value: value,
      ));
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterFilterCondition>
      totalDaysBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalDays',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension VentilationCycleQueryObject
    on QueryBuilder<VentilationCycle, VentilationCycle, QFilterCondition> {}

extension VentilationCycleQueryLinks
    on QueryBuilder<VentilationCycle, VentilationCycle, QFilterCondition> {}

extension VentilationCycleQuerySortBy
    on QueryBuilder<VentilationCycle, VentilationCycle, QSortBy> {
  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBarnIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBarnIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBirdCounts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdCounts', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBirdCountsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdCounts', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBreedIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'breedIndex', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBreedIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'breedIndex', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingHeaterIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingHeaterIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingHeaterIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingHeaterIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingSensorIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingSensorIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingSensorIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingSensorIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingZoneDistanceFromDoor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneDistanceFromDoor', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingZoneDistanceFromDoorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneDistanceFromDoor', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingZoneLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneLength', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByBroodingZoneLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneLength', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByInitialWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialWeightGrams', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByInitialWeightGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialWeightGrams', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByTotalDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalDays', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      sortByTotalDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalDays', Sort.desc);
    });
  }
}

extension VentilationCycleQuerySortThenBy
    on QueryBuilder<VentilationCycle, VentilationCycle, QSortThenBy> {
  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBarnIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBarnIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'barnIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBirdCounts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdCounts', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBirdCountsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdCounts', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBreedIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'breedIndex', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBreedIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'breedIndex', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingHeaterIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingHeaterIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingHeaterIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingHeaterIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingSensorIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingSensorIds', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingSensorIdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingSensorIds', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingZoneDistanceFromDoor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneDistanceFromDoor', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingZoneDistanceFromDoorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneDistanceFromDoor', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingZoneLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneLength', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByBroodingZoneLengthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broodingZoneLength', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByInitialWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialWeightGrams', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByInitialWeightGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialWeightGrams', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByTotalDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalDays', Sort.asc);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QAfterSortBy>
      thenByTotalDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalDays', Sort.desc);
    });
  }
}

extension VentilationCycleQueryWhereDistinct
    on QueryBuilder<VentilationCycle, VentilationCycle, QDistinct> {
  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct> distinctByBarnIds(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'barnIds', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBirdCounts({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'birdCounts', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBreedIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'breedIndex');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBroodingHeaterIds({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'broodingHeaterIds',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBroodingSensorIds({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'broodingSensorIds',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBroodingZoneDistanceFromDoor() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'broodingZoneDistanceFromDoor');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByBroodingZoneLength() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'broodingZoneLength');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByInitialWeightGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'initialWeightGrams');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isActive');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startDate');
    });
  }

  QueryBuilder<VentilationCycle, VentilationCycle, QDistinct>
      distinctByTotalDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalDays');
    });
  }
}

extension VentilationCycleQueryProperty
    on QueryBuilder<VentilationCycle, VentilationCycle, QQueryProperty> {
  QueryBuilder<VentilationCycle, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<VentilationCycle, String, QQueryOperations> barnIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'barnIds');
    });
  }

  QueryBuilder<VentilationCycle, String, QQueryOperations>
      birdCountsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'birdCounts');
    });
  }

  QueryBuilder<VentilationCycle, int, QQueryOperations> breedIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'breedIndex');
    });
  }

  QueryBuilder<VentilationCycle, String, QQueryOperations>
      broodingHeaterIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'broodingHeaterIds');
    });
  }

  QueryBuilder<VentilationCycle, String, QQueryOperations>
      broodingSensorIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'broodingSensorIds');
    });
  }

  QueryBuilder<VentilationCycle, double, QQueryOperations>
      broodingZoneDistanceFromDoorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'broodingZoneDistanceFromDoor');
    });
  }

  QueryBuilder<VentilationCycle, double, QQueryOperations>
      broodingZoneLengthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'broodingZoneLength');
    });
  }

  QueryBuilder<VentilationCycle, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<VentilationCycle, double, QQueryOperations>
      initialWeightGramsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'initialWeightGrams');
    });
  }

  QueryBuilder<VentilationCycle, bool, QQueryOperations> isActiveProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isActive');
    });
  }

  QueryBuilder<VentilationCycle, DateTime, QQueryOperations>
      startDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startDate');
    });
  }

  QueryBuilder<VentilationCycle, int, QQueryOperations> totalDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalDays');
    });
  }
}
