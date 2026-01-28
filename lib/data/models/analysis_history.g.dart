// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_history.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AnalysisHistoryAdapter extends TypeAdapter<AnalysisHistory> {
  @override
  final int typeId = 1;

  @override
  AnalysisHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AnalysisHistory(
      id: fields[0] as String,
      fileName: fields[1] as String,
      analyzedAt: fields[2] as DateTime,
      totalRows: fields[3] as int,
      totalColumns: fields[4] as int,
      numericColumns: fields[5] as int,
      categoricalColumns: fields[6] as int,
      anomalyCount: fields[7] as int,
      insights: (fields[8] as List).cast<String>(),
      statistics: (fields[9] as List).cast<StatisticsSnapshot>(),
      filePath: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AnalysisHistory obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.analyzedAt)
      ..writeByte(3)
      ..write(obj.totalRows)
      ..writeByte(4)
      ..write(obj.totalColumns)
      ..writeByte(5)
      ..write(obj.numericColumns)
      ..writeByte(6)
      ..write(obj.categoricalColumns)
      ..writeByte(7)
      ..write(obj.anomalyCount)
      ..writeByte(8)
      ..write(obj.insights)
      ..writeByte(9)
      ..write(obj.statistics)
      ..writeByte(10)
      ..write(obj.filePath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StatisticsSnapshotAdapter extends TypeAdapter<StatisticsSnapshot> {
  @override
  final int typeId = 2;

  @override
  StatisticsSnapshot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StatisticsSnapshot(
      columnName: fields[0] as String,
      mean: fields[1] as double,
      median: fields[2] as double,
      min: fields[3] as double,
      max: fields[4] as double,
      stdDev: fields[5] as double,
      count: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, StatisticsSnapshot obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.columnName)
      ..writeByte(1)
      ..write(obj.mean)
      ..writeByte(2)
      ..write(obj.median)
      ..writeByte(3)
      ..write(obj.min)
      ..writeByte(4)
      ..write(obj.max)
      ..writeByte(5)
      ..write(obj.stdDev)
      ..writeByte(6)
      ..write(obj.count);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatisticsSnapshotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
