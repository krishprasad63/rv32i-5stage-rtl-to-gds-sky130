## 1. State
S31, reading only, no flow run. Parent S30 (2966195). It records what we found about the 13,628,038 Magic DRC errors that lie inside the three SRAM macros (S27).
## 2. Goal of this step
Judge whether those errors are real defects or a mismatch between the standard Magic rules and the SRAM bitcell drawing.
## 3. What was run
Read-only: a per-rule count over the 542 MB Magic report of S27, greps of the PDK layer files and of the KLayout and Magic rule files, and a read of the OpenLane documentation page on OpenRAM macros. Nothing in S1 to S30 changed.
## 4. Evidence
The 12 most frequent Magic rules make 9.85 million of the 13.63 million errors (72 percent): diff/tap.9 1,483,680; li.1 1,116,952; licon.8 908,743; poly.8 904,058 (poly overhang of SRAM core transistor); diff/tap.1 897,099; licon.5a 866,860; licon.14 833,857; via.1a 784,924; poly.4 657,888; licon.1 495,329; li.3 453,697; diff/tap.10 448,263. All are drawing rules of transistor, contact and local interconnect layers, none of our routing metals. Magic prints Unknown layer/datatype for 22/21 and 22/22 (cfom maskAdd and maskDrop), 33/43 and 33/42 (cp1m maskAdd and maskDrop) and 235/0 (boundary) in the bitcell cells; the Magic tech file has no entry for them. The KLayout deck has 45 mentions of sram, a sram_exclude switch (default false, not set in our S27 defines) and a select pattern for cells named sky130_sram_*kbyte_* used for nsdm, psdm and nwell checks; KLayout DRC reported 0 on the full GDS. The OpenLane documentation page on OpenRAM (read through a summary tool) says sky130 SRAM cells have special DRC rules that the deck lacks, many Magic violations are expected, check them by hand, and the foundry checks DRC anyway.
## 5. Difficulty
After S27 I counted where the errors were but did not look at the rule names until asked, and S28 only blackboxed the macros. My first idea, that the unknown layers are SRAM marker layers, was wrong in detail: they are mask add and drop layers.
## 6. Options
Accept it as a documented rule mismatch and word the documents carefully. Read the rest of the KLayout deck to see how much of its 0 comes from SRAM exemptions. Run the shuttle or foundry precheck when a target is chosen. Mask hints cannot be applied in this Magic setup.
## 7. Why edited
Nothing was edited. This state only records a reading.
## 8. How edited
Not applicable. No file of S1 to S30 was changed.
## 9. Result
Everything points to a rule mismatch and not a defect: all errors sit inside the macros (none in our logic, S28 gives 0), the rules are bitcell geometry, Magic does not know the mask hint layers of those cells, KLayout reports 0, and the OpenLane page calls many Magic errors on sky130 SRAM expected. My belief is about 90 percent rule mismatch. In documents write: Magic reports 13.6 million errors inside the SRAM macros and none elsewhere; KLayout reports 0. Never write DRC clean.
## 10. Open points
Not proven: only the foundry or shuttle check can settle it. Not fully read: the places where the KLayout deck uses its SRAM exemptions, so part of its 0 may be by design. The OpenLane page was read through a summary tool, not line by line. Typical corner only for everything else.
