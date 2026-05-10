; ModuleID = 'test_uafx_demo.bc'
source_filename = "test_uafx_demo.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%union.pthread_mutex_t = type { %struct.__pthread_mutex_s }
%struct.__pthread_mutex_s = type { i32, i32, i32, i32, i32, i16, i16, %struct.__pthread_internal_list }
%struct.__pthread_internal_list = type { ptr, ptr }

@flag = dso_local local_unnamed_addr global i8 0, align 1, !dbg !0
@g0 = dso_local local_unnamed_addr global ptr null, align 8, !dbg !16
@lock = dso_local global %union.pthread_mutex_t zeroinitializer, align 8, !dbg !21
@g1 = dso_local local_unnamed_addr global ptr null, align 8, !dbg !19
@.str = private unnamed_addr constant [4 x i8] c"%c\0A\00", align 1, !dbg !5
@str = private unnamed_addr constant [59 x i8] c"A simple multi-entry program showing the cross-entry UAFs.\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local void @entry0() local_unnamed_addr #0 !dbg !64 {
  %1 = tail call noalias dereferenceable_or_null(16) ptr @malloc(i64 noundef 16) #10, !dbg !69
  tail call void @llvm.dbg.value(metadata ptr %1, metadata !68, metadata !DIExpression()), !dbg !70
  store ptr %1, ptr @g0, align 8, !dbg !71, !tbaa !72
  %2 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @lock) #11, !dbg !76
  store i8 1, ptr @flag, align 1, !dbg !77, !tbaa !78
  %3 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @lock) #11, !dbg !80
  tail call void @free(ptr noundef %1) #11, !dbg !81
  ret void, !dbg !82
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare !dbg !83 noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind
declare !dbg !91 i32 @pthread_mutex_lock(ptr noundef) local_unnamed_addr #2

; Function Attrs: nounwind
declare !dbg !96 i32 @pthread_mutex_unlock(ptr noundef) local_unnamed_addr #2

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare !dbg !97 void @free(ptr allocptr nocapture noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(readwrite, argmem: none, inaccessiblemem: none) uwtable
define dso_local void @entry1() local_unnamed_addr #4 !dbg !100 {
  %1 = load ptr, ptr @g0, align 8, !dbg !101, !tbaa !72
  store ptr %1, ptr @g1, align 8, !dbg !102, !tbaa !72
  ret void, !dbg !103
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @entry2() local_unnamed_addr #0 !dbg !104 {
  %1 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @lock) #11, !dbg !105
  %2 = load i8, ptr @flag, align 1, !dbg !106, !tbaa !78, !range !108, !noundef !109
  %3 = icmp eq i8 %2, 0, !dbg !106
  br i1 %3, label %4, label %9, !dbg !110

4:                                                ; preds = %0
  %5 = load ptr, ptr @g1, align 8, !dbg !111, !tbaa !72
  %6 = load i8, ptr %5, align 1, !dbg !113, !tbaa !114
  %7 = sext i8 %6 to i32, !dbg !113
  %8 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %7), !dbg !115
  br label %9, !dbg !116

9:                                                ; preds = %4, %0
  %10 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @lock) #11, !dbg !117
  ret void, !dbg !118
}

; Function Attrs: nofree nounwind
declare !dbg !119 noundef i32 @printf(ptr nocapture noundef readonly, ...) local_unnamed_addr #5

; Function Attrs: nofree noinline nounwind uwtable
define dso_local void @entry3() local_unnamed_addr #6 !dbg !126 {
  %1 = load ptr, ptr @g1, align 8, !dbg !127, !tbaa !72
  %2 = load i8, ptr %1, align 1, !dbg !128, !tbaa !114
  %3 = sext i8 %2 to i32, !dbg !128
  %4 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %3), !dbg !129
  ret void, !dbg !130
}

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #7 !dbg !131 {
  %1 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str), !dbg !134
  ret i32 0, !dbg !135
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.value(metadata, metadata, metadata) #8

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr nocapture noundef readonly) local_unnamed_addr #9

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(readwrite, argmem: none, inaccessiblemem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nofree nounwind }
attributes #10 = { nounwind allocsize(0) }
attributes #11 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!56, !57, !58, !59, !60, !61, !62}
!llvm.ident = !{!63}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "flag", scope: !2, file: !3, line: 7, type: !55, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "Ubuntu clang version 18.1.3 (1ubuntu1)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "test_uafx_demo.c", directory: "/mnt/c/Users/Dhruvik/Desktop/CNS/uafx/benchmark", checksumkind: CSK_MD5, checksum: "7caf3795e70290f0925a9fc0bf454bed")
!4 = !{!0, !5, !11, !16, !19, !21}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 26, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 32, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 4)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 480, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 60)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "g0", scope: !2, file: !3, line: 6, type: !18, isLocal: false, isDefinition: true)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "g1", scope: !2, file: !3, line: 6, type: !18, isLocal: false, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "lock", scope: !2, file: !3, line: 8, type: !23, isLocal: false, isDefinition: true)
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "pthread_mutex_t", file: !24, line: 72, baseType: !25)
!24 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/pthreadtypes.h", directory: "", checksumkind: CSK_MD5, checksum: "8a5acdbeec491eca11cf81cb1ef77ea7")
!25 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !24, line: 67, size: 320, elements: !26)
!26 = !{!27, !49, !53}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "__data", scope: !25, file: !24, line: 69, baseType: !28, size: 320)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__pthread_mutex_s", file: !29, line: 22, size: 320, elements: !30)
!29 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/struct_mutex.h", directory: "", checksumkind: CSK_MD5, checksum: "6b075eca9ab0e2d761b2afc4ecfab776")
!30 = !{!31, !33, !35, !36, !37, !38, !40, !41}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "__lock", scope: !28, file: !29, line: 24, baseType: !32, size: 32)
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "__count", scope: !28, file: !29, line: 25, baseType: !34, size: 32, offset: 32)
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "__owner", scope: !28, file: !29, line: 26, baseType: !32, size: 32, offset: 64)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "__nusers", scope: !28, file: !29, line: 28, baseType: !34, size: 32, offset: 96)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "__kind", scope: !28, file: !29, line: 32, baseType: !32, size: 32, offset: 128)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "__spins", scope: !28, file: !29, line: 34, baseType: !39, size: 16, offset: 160)
!39 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "__elision", scope: !28, file: !29, line: 35, baseType: !39, size: 16, offset: 176)
!41 = !DIDerivedType(tag: DW_TAG_member, name: "__list", scope: !28, file: !29, line: 36, baseType: !42, size: 128, offset: 192)
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "__pthread_list_t", file: !43, line: 55, baseType: !44)
!43 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/thread-shared-types.h", directory: "", checksumkind: CSK_MD5, checksum: "b9a7199822bce372686baacd32a9f4f3")
!44 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__pthread_internal_list", file: !43, line: 51, size: 128, elements: !45)
!45 = !{!46, !48}
!46 = !DIDerivedType(tag: DW_TAG_member, name: "__prev", scope: !44, file: !43, line: 53, baseType: !47, size: 64)
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !44, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "__next", scope: !44, file: !43, line: 54, baseType: !47, size: 64, offset: 64)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "__size", scope: !25, file: !24, line: 70, baseType: !50, size: 320)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 320, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 40)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "__align", scope: !25, file: !24, line: 71, baseType: !54, size: 64)
!54 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!55 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!56 = !{i32 7, !"Dwarf Version", i32 5}
!57 = !{i32 2, !"Debug Info Version", i32 3}
!58 = !{i32 1, !"wchar_size", i32 4}
!59 = !{i32 8, !"PIC Level", i32 2}
!60 = !{i32 7, !"PIE Level", i32 2}
!61 = !{i32 7, !"uwtable", i32 2}
!62 = !{i32 7, !"debug-info-assignment-tracking", i1 true}
!63 = !{!"Ubuntu clang version 18.1.3 (1ubuntu1)"}
!64 = distinct !DISubprogram(name: "entry0", scope: !3, file: !3, line: 10, type: !65, scopeLine: 10, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !67)
!65 = !DISubroutineType(types: !66)
!66 = !{null}
!67 = !{!68}
!68 = !DILocalVariable(name: "p", scope: !64, file: !3, line: 11, type: !18)
!69 = !DILocation(line: 11, column: 15, scope: !64)
!70 = !DILocation(line: 0, scope: !64)
!71 = !DILocation(line: 12, column: 8, scope: !64)
!72 = !{!73, !73, i64 0}
!73 = !{!"any pointer", !74, i64 0}
!74 = !{!"omnipotent char", !75, i64 0}
!75 = !{!"Simple C/C++ TBAA"}
!76 = !DILocation(line: 13, column: 5, scope: !64)
!77 = !DILocation(line: 14, column: 10, scope: !64)
!78 = !{!79, !79, i64 0}
!79 = !{!"_Bool", !74, i64 0}
!80 = !DILocation(line: 15, column: 5, scope: !64)
!81 = !DILocation(line: 16, column: 5, scope: !64)
!82 = !DILocation(line: 17, column: 1, scope: !64)
!83 = !DISubprogram(name: "malloc", scope: !84, file: !84, line: 672, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!84 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "7fa2ecb2348a66f8b44ab9a15abd0b72")
!85 = !DISubroutineType(types: !86)
!86 = !{!87, !88}
!87 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!88 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !89, line: 18, baseType: !90)
!89 = !DIFile(filename: "/usr/lib/llvm-18/lib/clang/18/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!90 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!91 = !DISubprogram(name: "pthread_mutex_lock", scope: !92, file: !92, line: 794, type: !93, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!92 = !DIFile(filename: "/usr/include/pthread.h", directory: "", checksumkind: CSK_MD5, checksum: "cbcd748b3d3ecaa7356dc2925b45d819")
!93 = !DISubroutineType(types: !94)
!94 = !{!32, !95}
!95 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!96 = !DISubprogram(name: "pthread_mutex_unlock", scope: !92, file: !92, line: 835, type: !93, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!97 = !DISubprogram(name: "free", scope: !84, file: !84, line: 687, type: !98, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!98 = !DISubroutineType(types: !99)
!99 = !{null, !87}
!100 = distinct !DISubprogram(name: "entry1", scope: !3, file: !3, line: 19, type: !65, scopeLine: 19, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!101 = !DILocation(line: 20, column: 10, scope: !100)
!102 = !DILocation(line: 20, column: 8, scope: !100)
!103 = !DILocation(line: 21, column: 1, scope: !100)
!104 = distinct !DISubprogram(name: "entry2", scope: !3, file: !3, line: 23, type: !65, scopeLine: 23, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!105 = !DILocation(line: 24, column: 5, scope: !104)
!106 = !DILocation(line: 25, column: 10, scope: !107)
!107 = distinct !DILexicalBlock(scope: !104, file: !3, line: 25, column: 9)
!108 = !{i8 0, i8 2}
!109 = !{}
!110 = !DILocation(line: 25, column: 9, scope: !104)
!111 = !DILocation(line: 26, column: 24, scope: !112)
!112 = distinct !DILexicalBlock(scope: !107, file: !3, line: 25, column: 16)
!113 = !DILocation(line: 26, column: 23, scope: !112)
!114 = !{!74, !74, i64 0}
!115 = !DILocation(line: 26, column: 9, scope: !112)
!116 = !DILocation(line: 27, column: 5, scope: !112)
!117 = !DILocation(line: 28, column: 5, scope: !104)
!118 = !DILocation(line: 29, column: 1, scope: !104)
!119 = !DISubprogram(name: "printf", scope: !120, file: !120, line: 363, type: !121, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!120 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1e435c46987a169d9f9186f63a512303")
!121 = !DISubroutineType(types: !122)
!122 = !{!32, !123, null}
!123 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !124)
!124 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !125, size: 64)
!125 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!126 = distinct !DISubprogram(name: "entry3", scope: !3, file: !3, line: 31, type: !65, scopeLine: 31, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!127 = !DILocation(line: 32, column: 20, scope: !126)
!128 = !DILocation(line: 32, column: 19, scope: !126)
!129 = !DILocation(line: 32, column: 5, scope: !126)
!130 = !DILocation(line: 33, column: 1, scope: !126)
!131 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 35, type: !132, scopeLine: 35, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!132 = !DISubroutineType(types: !133)
!133 = !{!32}
!134 = !DILocation(line: 36, column: 5, scope: !131)
!135 = !DILocation(line: 37, column: 5, scope: !131)
