// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCycleCollection on Isar {
  IsarCollection<Cycle> get cycles => this.collection();
}

const CycleSchema = CollectionSchema(
  name: r'Cycle',
  id: -367490427237494993,
  properties: {
    r'birdType': PropertySchema(
      id: 0,
      name: r'birdType',
      type: IsarType.string,
    ),
    r'birdWeight': PropertySchema(
      id: 1,
      name: r'birdWeight',
      type: IsarType.double,
    ),
    r'cycleDays': PropertySchema(
      id: 2,
      name: r'cycleDays',
      type: IsarType.long,
    ),
    r'dailyFeedIntake': PropertySchema(
      id: 3,
      name: r'dailyFeedIntake',
      type: IsarType.double,
    ),
    r'feedWithdrawn': PropertySchema(
      id: 4,
      name: r'feedWithdrawn',
      type: IsarType.double,
    ),
    r'houseDimensions': PropertySchema(
      id: 5,
      name: r'houseDimensions',
      type: IsarType.string,
    ),
    r'initialBirdsPerHouse': PropertySchema(
      id: 6,
      name: r'initialBirdsPerHouse',
      type: IsarType.string,
    ),
    r'initialChickWeight': PropertySchema(
      id: 7,
      name: r'initialChickWeight',
      type: IsarType.double,
    ),
    r'isActive': PropertySchema(
      id: 8,
      name: r'isActive',
      type: IsarType.bool,
    ),
    r'medications': PropertySchema(
      id: 9,
      name: r'medications',
      type: IsarType.stringList,
    ),
    r'month': PropertySchema(
      id: 10,
      name: r'month',
      type: IsarType.long,
    ),
    r'name': PropertySchema(
      id: 11,
      name: r'name',
      type: IsarType.string,
    ),
    r'notes': PropertySchema(
      id: 12,
      name: r'notes',
      type: IsarType.string,
    ),
    r'numberOfBirds': PropertySchema(
      id: 13,
      name: r'numberOfBirds',
      type: IsarType.long,
    ),
    r'numberOfHouses': PropertySchema(
      id: 14,
      name: r'numberOfHouses',
      type: IsarType.long,
    ),
    r'saleDuration': PropertySchema(
      id: 15,
      name: r'saleDuration',
      type: IsarType.long,
    ),
    r'saleStartAge': PropertySchema(
      id: 16,
      name: r'saleStartAge',
      type: IsarType.long,
    ),
    r'startDate': PropertySchema(
      id: 17,
      name: r'startDate',
      type: IsarType.dateTime,
    ),
    r'vaccinations': PropertySchema(
      id: 18,
      name: r'vaccinations',
      type: IsarType.stringList,
    ),
    r'weightAtSale': PropertySchema(
      id: 19,
      name: r'weightAtSale',
      type: IsarType.double,
    ),
    r'year': PropertySchema(
      id: 20,
      name: r'year',
      type: IsarType.long,
    )
  },
  estimateSize: _cycleEstimateSize,
  serialize: _cycleSerialize,
  deserialize: _cycleDeserialize,
  deserializeProp: _cycleDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'days': LinkSchema(
      id: 4874985487140829263,
      name: r'days',
      target: r'CycleDay',
      single: false,
      linkName: r'cycle',
    )
  },
  embeddedSchemas: {},
  getId: _cycleGetId,
  getLinks: _cycleGetLinks,
  attach: _cycleAttach,
  version: '3.1.0+1',
);

int _cycleEstimateSize(
  Cycle object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.birdType;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.houseDimensions;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.initialBirdsPerHouse;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.medications;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  bytesCount += 3 + object.name.length * 3;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.vaccinations;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  return bytesCount;
}

void _cycleSerialize(
  Cycle object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.birdType);
  writer.writeDouble(offsets[1], object.birdWeight);
  writer.writeLong(offsets[2], object.cycleDays);
  writer.writeDouble(offsets[3], object.dailyFeedIntake);
  writer.writeDouble(offsets[4], object.feedWithdrawn);
  writer.writeString(offsets[5], object.houseDimensions);
  writer.writeString(offsets[6], object.initialBirdsPerHouse);
  writer.writeDouble(offsets[7], object.initialChickWeight);
  writer.writeBool(offsets[8], object.isActive);
  writer.writeStringList(offsets[9], object.medications);
  writer.writeLong(offsets[10], object.month);
  writer.writeString(offsets[11], object.name);
  writer.writeString(offsets[12], object.notes);
  writer.writeLong(offsets[13], object.numberOfBirds);
  writer.writeLong(offsets[14], object.numberOfHouses);
  writer.writeLong(offsets[15], object.saleDuration);
  writer.writeLong(offsets[16], object.saleStartAge);
  writer.writeDateTime(offsets[17], object.startDate);
  writer.writeStringList(offsets[18], object.vaccinations);
  writer.writeDouble(offsets[19], object.weightAtSale);
  writer.writeLong(offsets[20], object.year);
}

Cycle _cycleDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Cycle();
  object.birdType = reader.readStringOrNull(offsets[0]);
  object.birdWeight = reader.readDoubleOrNull(offsets[1]);
  object.cycleDays = reader.readLong(offsets[2]);
  object.dailyFeedIntake = reader.readDoubleOrNull(offsets[3]);
  object.feedWithdrawn = reader.readDoubleOrNull(offsets[4]);
  object.houseDimensions = reader.readStringOrNull(offsets[5]);
  object.id = id;
  object.initialBirdsPerHouse = reader.readStringOrNull(offsets[6]);
  object.initialChickWeight = reader.readDoubleOrNull(offsets[7]);
  object.isActive = reader.readBool(offsets[8]);
  object.medications = reader.readStringList(offsets[9]);
  object.month = reader.readLongOrNull(offsets[10]);
  object.name = reader.readString(offsets[11]);
  object.notes = reader.readStringOrNull(offsets[12]);
  object.numberOfBirds = reader.readLongOrNull(offsets[13]);
  object.numberOfHouses = reader.readLongOrNull(offsets[14]);
  object.saleDuration = reader.readLongOrNull(offsets[15]);
  object.saleStartAge = reader.readLongOrNull(offsets[16]);
  object.startDate = reader.readDateTime(offsets[17]);
  object.vaccinations = reader.readStringList(offsets[18]);
  object.weightAtSale = reader.readDoubleOrNull(offsets[19]);
  object.year = reader.readLongOrNull(offsets[20]);
  return object;
}

P _cycleDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readDoubleOrNull(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset)) as P;
    case 4:
      return (reader.readDoubleOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDoubleOrNull(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readStringList(offset)) as P;
    case 10:
      return (reader.readLongOrNull(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readStringOrNull(offset)) as P;
    case 13:
      return (reader.readLongOrNull(offset)) as P;
    case 14:
      return (reader.readLongOrNull(offset)) as P;
    case 15:
      return (reader.readLongOrNull(offset)) as P;
    case 16:
      return (reader.readLongOrNull(offset)) as P;
    case 17:
      return (reader.readDateTime(offset)) as P;
    case 18:
      return (reader.readStringList(offset)) as P;
    case 19:
      return (reader.readDoubleOrNull(offset)) as P;
    case 20:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cycleGetId(Cycle object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cycleGetLinks(Cycle object) {
  return [object.days];
}

void _cycleAttach(IsarCollection<dynamic> col, Id id, Cycle object) {
  object.id = id;
  object.days.attach(col, col.isar.collection<CycleDay>(), r'days', id);
}

extension CycleQueryWhereSort on QueryBuilder<Cycle, Cycle, QWhere> {
  QueryBuilder<Cycle, Cycle, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CycleQueryWhere on QueryBuilder<Cycle, Cycle, QWhereClause> {
  QueryBuilder<Cycle, Cycle, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Cycle, Cycle, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterWhereClause> idBetween(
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

extension CycleQueryFilter on QueryBuilder<Cycle, Cycle, QFilterCondition> {
  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'birdType',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'birdType',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'birdType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'birdType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'birdType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'birdType',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'birdType',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'birdWeight',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'birdWeight',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'birdWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'birdWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'birdWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> birdWeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'birdWeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> cycleDaysEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cycleDays',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> cycleDaysGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cycleDays',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> cycleDaysLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cycleDays',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> cycleDaysBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cycleDays',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'dailyFeedIntake',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'dailyFeedIntake',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dailyFeedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dailyFeedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dailyFeedIntake',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> dailyFeedIntakeBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dailyFeedIntake',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'feedWithdrawn',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'feedWithdrawn',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feedWithdrawn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feedWithdrawn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feedWithdrawn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> feedWithdrawnBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feedWithdrawn',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'houseDimensions',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'houseDimensions',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'houseDimensions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'houseDimensions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'houseDimensions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> houseDimensionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'houseDimensions',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      houseDimensionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'houseDimensions',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'initialBirdsPerHouse',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'initialBirdsPerHouse',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialBirdsPerHouseEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialBirdsPerHouseBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'initialBirdsPerHouse',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'initialBirdsPerHouse',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialBirdsPerHouseMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'initialBirdsPerHouse',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'initialBirdsPerHouse',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialBirdsPerHouseIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'initialBirdsPerHouse',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialChickWeightIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'initialChickWeight',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialChickWeightIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'initialChickWeight',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialChickWeightEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'initialChickWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      initialChickWeightGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'initialChickWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialChickWeightLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'initialChickWeight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> initialChickWeightBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'initialChickWeight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> isActiveEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isActive',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'medications',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'medications',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementEqualTo(
    String value, {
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      medicationsElementGreaterThan(
    String value, {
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementLessThan(
    String value, {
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementBetween(
    String lower,
    String upper, {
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      medicationsElementStartsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementEndsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'medications',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsElementMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'medications',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      medicationsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'medications',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      medicationsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'medications',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      medicationsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> medicationsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'medications',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'month',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'month',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> monthBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'month',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameEqualTo(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameGreaterThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameLessThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameBetween(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameStartsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameEndsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesEqualTo(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesGreaterThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesLessThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesBetween(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesStartsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesEndsWith(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'numberOfBirds',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'numberOfBirds',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numberOfBirds',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'numberOfBirds',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'numberOfBirds',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfBirdsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'numberOfBirds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'numberOfHouses',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'numberOfHouses',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numberOfHouses',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'numberOfHouses',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'numberOfHouses',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> numberOfHousesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'numberOfHouses',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'saleDuration',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'saleDuration',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saleDuration',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saleDuration',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saleDuration',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleDurationBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saleDuration',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'saleStartAge',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'saleStartAge',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saleStartAge',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saleStartAge',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saleStartAge',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> saleStartAgeBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saleStartAge',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> startDateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> startDateGreaterThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> startDateLessThan(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> startDateBetween(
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

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'vaccinations',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'vaccinations',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      vaccinationsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'vaccinations',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      vaccinationsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'vaccinations',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsElementMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'vaccinations',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      vaccinationsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vaccinations',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      vaccinationsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'vaccinations',
        value: '',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition>
      vaccinationsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> vaccinationsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'vaccinations',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weightAtSale',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weightAtSale',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weightAtSale',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weightAtSale',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weightAtSale',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> weightAtSaleBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weightAtSale',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'year',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'year',
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> yearBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'year',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension CycleQueryObject on QueryBuilder<Cycle, Cycle, QFilterCondition> {}

extension CycleQueryLinks on QueryBuilder<Cycle, Cycle, QFilterCondition> {
  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> days(
      FilterQuery<CycleDay> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'days');
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'days', length, true, length, true);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'days', 0, true, 0, true);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'days', 0, false, 999999, true);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'days', 0, true, length, include);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'days', length, include, 999999, true);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterFilterCondition> daysLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'days', lower, includeLower, upper, includeUpper);
    });
  }
}

extension CycleQuerySortBy on QueryBuilder<Cycle, Cycle, QSortBy> {
  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByBirdType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdType', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByBirdTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdType', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByBirdWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdWeight', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByBirdWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdWeight', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByCycleDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDays', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByCycleDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDays', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByDailyFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyFeedIntake', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByDailyFeedIntakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyFeedIntake', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByFeedWithdrawn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedWithdrawn', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByFeedWithdrawnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedWithdrawn', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByHouseDimensions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseDimensions', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByHouseDimensionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseDimensions', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByInitialBirdsPerHouse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialBirdsPerHouse', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByInitialBirdsPerHouseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialBirdsPerHouse', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByInitialChickWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialChickWeight', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByInitialChickWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialChickWeight', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByMonthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNumberOfBirds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfBirds', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNumberOfBirdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfBirds', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNumberOfHouses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfHouses', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByNumberOfHousesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfHouses', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortBySaleDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleDuration', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortBySaleDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleDuration', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortBySaleStartAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleStartAge', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortBySaleStartAgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleStartAge', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByWeightAtSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightAtSale', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByWeightAtSaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightAtSale', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> sortByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension CycleQuerySortThenBy on QueryBuilder<Cycle, Cycle, QSortThenBy> {
  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByBirdType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdType', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByBirdTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdType', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByBirdWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdWeight', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByBirdWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'birdWeight', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByCycleDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDays', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByCycleDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cycleDays', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByDailyFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyFeedIntake', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByDailyFeedIntakeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyFeedIntake', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByFeedWithdrawn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedWithdrawn', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByFeedWithdrawnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feedWithdrawn', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByHouseDimensions() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseDimensions', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByHouseDimensionsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'houseDimensions', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByInitialBirdsPerHouse() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialBirdsPerHouse', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByInitialBirdsPerHouseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialBirdsPerHouse', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByInitialChickWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialChickWeight', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByInitialChickWeightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'initialChickWeight', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByMonthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNumberOfBirds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfBirds', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNumberOfBirdsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfBirds', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNumberOfHouses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfHouses', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByNumberOfHousesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numberOfHouses', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenBySaleDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleDuration', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenBySaleDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleDuration', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenBySaleStartAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleStartAge', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenBySaleStartAgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saleStartAge', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByWeightAtSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightAtSale', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByWeightAtSaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weightAtSale', Sort.desc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<Cycle, Cycle, QAfterSortBy> thenByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension CycleQueryWhereDistinct on QueryBuilder<Cycle, Cycle, QDistinct> {
  QueryBuilder<Cycle, Cycle, QDistinct> distinctByBirdType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'birdType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByBirdWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'birdWeight');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByCycleDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cycleDays');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByDailyFeedIntake() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dailyFeedIntake');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByFeedWithdrawn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feedWithdrawn');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByHouseDimensions(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'houseDimensions',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByInitialBirdsPerHouse(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'initialBirdsPerHouse',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByInitialChickWeight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'initialChickWeight');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isActive');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByMedications() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'medications');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'month');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByNumberOfBirds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'numberOfBirds');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByNumberOfHouses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'numberOfHouses');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctBySaleDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saleDuration');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctBySaleStartAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saleStartAge');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startDate');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByVaccinations() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vaccinations');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByWeightAtSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weightAtSale');
    });
  }

  QueryBuilder<Cycle, Cycle, QDistinct> distinctByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'year');
    });
  }
}

extension CycleQueryProperty on QueryBuilder<Cycle, Cycle, QQueryProperty> {
  QueryBuilder<Cycle, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Cycle, String?, QQueryOperations> birdTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'birdType');
    });
  }

  QueryBuilder<Cycle, double?, QQueryOperations> birdWeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'birdWeight');
    });
  }

  QueryBuilder<Cycle, int, QQueryOperations> cycleDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cycleDays');
    });
  }

  QueryBuilder<Cycle, double?, QQueryOperations> dailyFeedIntakeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dailyFeedIntake');
    });
  }

  QueryBuilder<Cycle, double?, QQueryOperations> feedWithdrawnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feedWithdrawn');
    });
  }

  QueryBuilder<Cycle, String?, QQueryOperations> houseDimensionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'houseDimensions');
    });
  }

  QueryBuilder<Cycle, String?, QQueryOperations>
      initialBirdsPerHouseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'initialBirdsPerHouse');
    });
  }

  QueryBuilder<Cycle, double?, QQueryOperations> initialChickWeightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'initialChickWeight');
    });
  }

  QueryBuilder<Cycle, bool, QQueryOperations> isActiveProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isActive');
    });
  }

  QueryBuilder<Cycle, List<String>?, QQueryOperations> medicationsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'medications');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> monthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'month');
    });
  }

  QueryBuilder<Cycle, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Cycle, String?, QQueryOperations> notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> numberOfBirdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'numberOfBirds');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> numberOfHousesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'numberOfHouses');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> saleDurationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saleDuration');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> saleStartAgeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saleStartAge');
    });
  }

  QueryBuilder<Cycle, DateTime, QQueryOperations> startDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startDate');
    });
  }

  QueryBuilder<Cycle, List<String>?, QQueryOperations> vaccinationsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vaccinations');
    });
  }

  QueryBuilder<Cycle, double?, QQueryOperations> weightAtSaleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weightAtSale');
    });
  }

  QueryBuilder<Cycle, int?, QQueryOperations> yearProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'year');
    });
  }
}
