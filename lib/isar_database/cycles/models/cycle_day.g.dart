// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle_day.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCycleDayCollection on Isar {
  IsarCollection<CycleDay> get cycleDays => this.collection();
}

const CycleDaySchema = CollectionSchema(
  name: r'CycleDay',
  id: 304290579699118064,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'dayNumber': PropertySchema(
      id: 1,
      name: r'dayNumber',
      type: IsarType.long,
    )
  },
  estimateSize: _cycleDayEstimateSize,
  serialize: _cycleDaySerialize,
  deserialize: _cycleDayDeserialize,
  deserializeProp: _cycleDayDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'cycle': LinkSchema(
      id: 6770935571806932257,
      name: r'cycle',
      target: r'Cycle',
      single: true,
    ),
    r'records': LinkSchema(
      id: 4615223422952043076,
      name: r'records',
      target: r'DailyRecord',
      single: false,
      linkName: r'cycleDay',
    ),
    r'houseStats': LinkSchema(
      id: -5923303174653386652,
      name: r'houseStats',
      target: r'DailyHouseStats',
      single: false,
      linkName: r'cycleDay',
    )
  },
  embeddedSchemas: {},
  getId: _cycleDayGetId,
  getLinks: _cycleDayGetLinks,
  attach: _cycleDayAttach,
  version: '3.1.0+1',
);

int _cycleDayEstimateSize(
  CycleDay object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _cycleDaySerialize(
  CycleDay object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeLong(offsets[1], object.dayNumber);
}

CycleDay _cycleDayDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CycleDay();
  object.date = reader.readDateTime(offsets[0]);
  object.dayNumber = reader.readLong(offsets[1]);
  object.id = id;
  return object;
}

P _cycleDayDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cycleDayGetId(CycleDay object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cycleDayGetLinks(CycleDay object) {
  return [object.cycle, object.records, object.houseStats];
}

void _cycleDayAttach(IsarCollection<dynamic> col, Id id, CycleDay object) {
  object.id = id;
  object.cycle.attach(col, col.isar.collection<Cycle>(), r'cycle', id);
  object.records
      .attach(col, col.isar.collection<DailyRecord>(), r'records', id);
  object.houseStats
      .attach(col, col.isar.collection<DailyHouseStats>(), r'houseStats', id);
}

extension CycleDayQueryWhereSort on QueryBuilder<CycleDay, CycleDay, QWhere> {
  QueryBuilder<CycleDay, CycleDay, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CycleDayQueryWhere on QueryBuilder<CycleDay, CycleDay, QWhereClause> {
  QueryBuilder<CycleDay, CycleDay, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<CycleDay, CycleDay, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterWhereClause> idBetween(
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

extension CycleDayQueryFilter
    on QueryBuilder<CycleDay, CycleDay, QFilterCondition> {
  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dateGreaterThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dateLessThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dateBetween(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dayNumberEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dayNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dayNumberGreaterThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dayNumberLessThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> dayNumberBetween(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> idBetween(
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
}

extension CycleDayQueryObject
    on QueryBuilder<CycleDay, CycleDay, QFilterCondition> {}

extension CycleDayQueryLinks
    on QueryBuilder<CycleDay, CycleDay, QFilterCondition> {
  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> cycle(
      FilterQuery<Cycle> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'cycle');
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> cycleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'cycle', 0, true, 0, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> records(
      FilterQuery<DailyRecord> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'records');
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> recordsLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'records', length, true, length, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> recordsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'records', 0, true, 0, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> recordsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'records', 0, false, 999999, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> recordsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'records', 0, true, length, include);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      recordsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'records', length, include, 999999, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> recordsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'records', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> houseStats(
      FilterQuery<DailyHouseStats> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'houseStats');
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      houseStatsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'houseStats', length, true, length, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition> houseStatsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'houseStats', 0, true, 0, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      houseStatsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'houseStats', 0, false, 999999, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      houseStatsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'houseStats', 0, true, length, include);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      houseStatsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'houseStats', length, include, 999999, true);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterFilterCondition>
      houseStatsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'houseStats', lower, includeLower, upper, includeUpper);
    });
  }
}

extension CycleDayQuerySortBy on QueryBuilder<CycleDay, CycleDay, QSortBy> {
  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> sortByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> sortByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }
}

extension CycleDayQuerySortThenBy
    on QueryBuilder<CycleDay, CycleDay, QSortThenBy> {
  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.asc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenByDayNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dayNumber', Sort.desc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CycleDay, CycleDay, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }
}

extension CycleDayQueryWhereDistinct
    on QueryBuilder<CycleDay, CycleDay, QDistinct> {
  QueryBuilder<CycleDay, CycleDay, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<CycleDay, CycleDay, QDistinct> distinctByDayNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dayNumber');
    });
  }
}

extension CycleDayQueryProperty
    on QueryBuilder<CycleDay, CycleDay, QQueryProperty> {
  QueryBuilder<CycleDay, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CycleDay, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<CycleDay, int, QQueryOperations> dayNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dayNumber');
    });
  }
}
