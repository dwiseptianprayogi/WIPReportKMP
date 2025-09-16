DECLARE @Company NVARCHAR(10) = 'KMP'
--DECLARE @DateFrom DATE = '2022-10-01'
--DECLARE @DateTo DATE = '2022-10-31'

;
WITH BaseLineLv1 AS (
    SELECT 'A' DataType, '1. Clay Preparation' Section 
    UNION ALL SELECT 'B' DataType, '2. Aging Yard' Section 
    UNION ALL SELECT 'C' DataType, '3. Glaze Preparation' Section 
    UNION ALL SELECT 'C' DataType, '4. Glaze Production Issued' Section 
    UNION ALL SELECT 'D' DataType, '5. Forming' Section 
    UNION ALL SELECT 'E' DataType, '6. Glazing' Section 
    UNION ALL SELECT 'F' DataType, '7. Loading' Section 
    UNION ALL SELECT 'G' DataType, '8. Firing' Section 
    UNION ALL SELECT 'H' DataType, '9. Sorting' Section 
    UNION ALL SELECT 'I' DataType, '10. Biscuit' Section 
),
BaseLineLv2 AS (
    SELECT '1. - Regular Milenio' SubSection
    UNION ALL SELECT '2. - Regular Espanica' SubSection
    UNION ALL SELECT '3. - Regular Full Flat' SubSection
	UNION ALL SELECT '4. - Irregular Milenio' SubSection
	UNION ALL SELECT '5. - Irregular Espanica' SubSection
    UNION ALL SELECT '6. - Irregular Full Flat' SubSection
),
BaseLineLv3 AS (
	--SELECT '0. -'  SubSectionLv2
 --   UNION ALL 
	SELECT '1. - Line 1' SubSectionLv2 
    UNION ALL SELECT '2. - Line 2' SubSectionLv2 
    UNION ALL SELECT '3. - Line 3' SubSectionLv2 
),
BaseLineLv4 AS (
    --SELECT '1. - Unloading' SubSectionlv2
    --UNION ALL 
	SELECT '2. - KW 1' SubSectionlv2
    UNION ALL SELECT '3. - KW 2' SubSectionlv2
    UNION ALL SELECT '4. - KW 3' SubSectionlv2
    UNION ALL SELECT '5. - Scrapt' SubSectionlv2
    --UNION ALL SELECT '6. - Total' SubSectionlv2
),
BaseColumn AS (
    --SELECT '1. Unit' ColumnLv1, '0. -' ColumnLv2
    --UNION ALL 
	SELECT '2. Begining Stock' ColumnLv1, '1. -' ColumnLv2
    UNION ALL SELECT '3. Incoming' ColumnLv1, '2. Production' ColumnLv2
    UNION ALL SELECT '3. Incoming' ColumnLv1, '3. Other' ColumnLv2
    UNION ALL SELECT '4. Outgoing' ColumnLv1, '4. Production' ColumnLv2
    UNION ALL SELECT '4. Outgoing' ColumnLv1, '5. Other' ColumnLv2
),
-- Only join tables when needed based on DataType
CombinedData AS (
 --   -- For DataType D, E, H, I (needs Lv2)
    SELECT 
        T1.DataType, 
        T1.Section, 
        T2.SubSection,
		T4.SubSectionlv2,
        T5.ColumnLv1,
        T5.ColumnLv2
    FROM BaseLineLv1 T1
    CROSS JOIN BaseLineLv2 T2
    CROSS JOIN BaseLineLv4 T4 
    CROSS JOIN BaseColumn T5
    WHERE T1.DataType IN ('H')
    
    UNION ALL

    SELECT 
        T1.DataType, 
        T1.Section, 
		T2.SubSection,
		--CONCAT(T3.SubSectionLv2, ' ( ', SUBSTRING(T2.SubSection, 6, 50), ' )') AS SubSection,
		CONCAT(T3.SubSectionLv2, ' ( ', SUBSTRING(T2.SubSection, 6, 50), ' )')  SubSectionLv2,
        T5.ColumnLv1,
        T5.ColumnLv2
    FROM BaseLineLv1 T1
    CROSS JOIN BaseLineLv2 T2
	CROSS JOIN BaseLineLv3 T3
    CROSS JOIN BaseColumn T5
    WHERE T1.DataType IN ('F', 'G')

	UNION ALL
    
    ---- For DataType F, G (needs Lv2 and Lv3)
    SELECT 
        T1.DataType, 
        T1.Section, 
		T2.SubSection,
		CASE
			WHEN T1.DataType IN ('F', 'G') THEN CONCAT('0.', SUBSTRING(T2.SubSection, 3,50), ' Adjusment')
			ELSE '-'
		END SubSectionLv2,
        --'-' AS SubSectionLv2,
        T5.ColumnLv1,
        T5.ColumnLv2
    FROM BaseLineLv1 T1
    CROSS JOIN BaseLineLv2 T2
    CROSS JOIN BaseColumn T5
    WHERE T1.DataType IN ('D', 'E', 'F', 'G', 'I')
    
    UNION ALL
    
    ---- For other DataTypes (A, B, C)
    SELECT 
        T1.DataType, 
        T1.Section, 
        '-' AS SubSection,
        '-' AS SubSectionLv2,
        T5.ColumnLv1,
        T5.ColumnLv2
    FROM BaseLineLv1 T1
    CROSS JOIN BaseColumn T5
    WHERE T1.DataType IN ('A', 'B', 'C')
), 

BaseData AS (
SELECT 
    DataType, 
    Section, 
    SubSection, 
    SubSectionLv2,
	CASE 
		WHEN DataType IN ('F') AND LEFT(SubSection, 1) = 1 AND LEFT(SubSectionlv2, 1) = 1 THEN '1'
		WHEN DataType IN ('F') AND LEFT(SubSection, 1) = 2 AND LEFT(SubSectionlv2, 1) = 2 THEN '1'
		WHEN DataType IN ('F') AND LEFT(SubSection, 1) = 3 AND LEFT(SubSectionlv2, 1) = 3 THEN '1'
		WHEN DataType IN ('F') AND SubSection LIKE '%- Regular%' AND SubSectionlv2 LIKE '%- Regular%' THEN '1'
		WHEN DataType IN ('F') AND SubSection LIKE '%Irregular%' THEN '1'
		
		WHEN DataType IN ('G') AND LEFT(SubSection, 1) = 1 AND (LEFT(SubSectionlv2, 1) = 1 OR LEFT(SubSectionlv2, 1) = 2) THEN '1'
		WHEN DataType IN ('G') AND LEFT(SubSection, 1) = 2 AND (LEFT(SubSectionlv2, 1) = 1 OR LEFT(SubSectionlv2, 1) = 2) THEN '1'
		WHEN DataType IN ('G') AND LEFT(SubSection, 1) = 3 AND LEFT(SubSectionlv2, 1) = 3 THEN '1'
		WHEN DataType IN ('G') AND SubSection LIKE '%- Regular%' AND SubSectionlv2 LIKE '%- Regular%'  THEN '1'
		WHEN DataType IN ('G') AND SubSection LIKE '%Irregular%' THEN '1'
		ELSE '0'
	END	RowStatus,
    ColumnLv1, 
    ColumnLv2,
    0 AS Qty 
FROM CombinedData
--WHERE (DataType <> 'F' AND DataType <> 'G') 
--	OR (DataType = F)
--GROUP BY     
--	DataType, 
--    Section, 
--    SubSection, 
--    SubSectionLv2, 
--    ColumnLv1, 
--    ColumnLv2
--    --0 AS Qty 
), 
Mutation AS (
    SELECT 
        T1.Company, T1.PartNum,
        CASE 
            WHEN T1.ProdCode = 'RK01' THEN 'A' 
			WHEN T1.PartNum = 'MG' AND ProdCode = 'AGED' THEN 'B'
			WHEN T1.ProdCode IN ('RK02', 'RK03', 'RK04', 'RW03') THEN 'C'
			WHEN T1.CommercialCategory = 'GF' THEN 'C'
            --WHEN T1.ProdCode = 'GLAZPREP' THEN 'C'

			--WHEN (T1.PartNum LIKE '%FD%') THEN 'D'
			--WHEN (T1.PartNum LIKE '%D0001') OR (T1.PartNum LIKE '%D000' AND T1.PartNum NOT LIKE '1%') THEN 'D'

			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'

			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D0001')) THEN 'D'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN 'D'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G0001' THEN 'E'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G0001' THEN 'E'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G0001' THEN 'E'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1'THEN 'E'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1'THEN 'E'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1'THEN 'E'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L0001' THEN 'F'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L0001' THEN 'F'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L0001' THEN 'F'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN 'F'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN 'F'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' THEN 'F'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F0001' THEN 'G'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F0001' THEN 'G'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F0001' THEN 'G'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN 'G'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN 'G'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN 'G'

			--WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') THEN 'H'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%0001' THEN 'H'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1'THEN 'H'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1'THEN 'H'
			
			--WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%UNG%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN 'I'
		END DataType, 
		CASE 
			WHEN T1.ProdCode = 'RK01' THEN '1. Clay Preparation'
			WHEN T1.PartNum = 'MG' AND ProdCode = 'AGED' THEN '2. Aging Yard'
			WHEN T1.ProdCode IN ('RK02', 'RK03', 'RK04', 'RW03') THEN '3. Glaze Preparation'
			WHEN T1.CommercialCategory = 'GF' AND T4.OpCode = 'MILING' THEN '3. Glaze Preparation'
			WHEN T1.CommercialCategory = 'GF' AND T4.OpCode = 'GLAZING' THEN '4. Glaze Production Issued'
            --WHEN T1.ProdCode = 'GLAZPREP' THEN '4. Glaze Production Issued'
			
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'

			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D0001')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '5. Forming'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G0001' THEN '6. Glazing'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G0001' THEN '6. Glazing'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G0001' THEN '6. Glazing'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '6. Glazing'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '6. Glazing'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '6. Glazing'
			
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L0001' THEN '7. Loading'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L0001' THEN '7. Loading'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L0001' THEN '7. Loading'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN '7. Loading'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN '7. Loading'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' THEN '7. Loading'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F0001' THEN '8. Firing'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F0001' THEN '8. Firing'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F0001' THEN '8. Firing'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '8. Firing'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '8. Firing'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '8. Firing'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%0001' THEN '9. Sorting'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1'THEN '9. Sorting'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1'THEN '9. Sorting'

			--WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE '%UNG%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '10. BisCuit'
			
		END Section,
		CASE 
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD0001')) THEN '1'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD0001')) THEN '2'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD0001')) THEN '3'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '4'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '5'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%FD000%' AND T1.PartNum NOT LIKE '%1')) THEN '6'

			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D0001')) THEN '1'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D0001')) THEN '2'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D0001')) THEN '3'
			WHEN T1.PartNum LIKE 'KMI%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '4'
			WHEN T1.PartNum LIKE 'KES%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '5'
			WHEN T1.PartNum LIKE 'KFF%' AND ((T1.PartNum LIKE '%D000%' AND T1.PartNum NOT LIKE '%1')) THEN '6'
			
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G0001' THEN '1'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G0001' THEN '2'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G0001' THEN '3'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '4'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '5'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%G000%' AND T1.PartNum NOT LIKE '%1' THEN '6'
			
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L0001' THEN '1'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L0001' THEN '2'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L0001' THEN '3'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN '4'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' THEN '5'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' THEN '6'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F0001' THEN '1'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F0001' THEN '2'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F0001' THEN '3'
            WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '4'
            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '5'
            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' THEN '6'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%0001' THEN '1'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%0001' THEN '2'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%0001' THEN '3'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '4'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '5'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1', '2', '3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '6'
			
            --WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%UNG%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '4'
            --WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%UNG%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '5'
            --WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%UNG%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '6'
			ELSE '-'
		END SubSection,
		CASE 
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L0001' AND T3.ResourceID LIKE '%L1%' THEN '1'
			--WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L0001' AND T2.TranType IN ('ADJ-QTY', 'STK-ASM') THEN '1'

			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L0001' AND T3.ResourceID LIKE '%L2%' THEN '2'
			--WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L0001' AND T2.TranType IN ('ADJ-QTY', 'STK-ASM') THEN '3'

			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L0001' AND T3.ResourceID LIKE '%L3%' THEN '3'
			--WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L0001' AND T2.TranType IN ('ADJ-QTY', 'STK-ASM') THEN '3'
            
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%' THEN '2'
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%' THEN '3'

            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%' THEN '2'
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%L000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%' THEN '3'

            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%'THEN '1'
			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%'THEN '2'
			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%L000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%'THEN '3'

			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F0001' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F0001' AND T3.ResourceID LIKE '%L2%' THEN '2'
            
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F0001' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F0001' AND T3.ResourceID LIKE '%L2%' THEN '2'

			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F0001' AND T3.ResourceID LIKE '%L3%' THEN '3'
            
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%' THEN '2'
			WHEN T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%' THEN '3'

            WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%' THEN '1'
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%' THEN '2'
			WHEN T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%F000%' AND T1.PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%' THEN '3'

            WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L1%'THEN '1'
			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L2%'THEN '2'
			WHEN T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%F000%' AND T1. PartNum NOT LIKE '%1' AND T3.ResourceID LIKE '%L3%'THEN '3'
			
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%0001' THEN '2'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%0001' THEN '3'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%0001' THEN '4'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%0001' THEN '2'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%0001' THEN '3'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%0001' THEN '4'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%0001' THEN '2'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%0001' THEN '3'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%0001' THEN '4'

            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '2'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '3'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KMI%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '4'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '2'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '3'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KES%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '4'

			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('1') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '2'
			WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('2') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '3'
            WHEN SUBSTRING(T1.PartNum, 7, 1) IN ('3') AND T1.ClassID IN ('FG', 'FGIE', 'FGIF', 'FGIM', 'FGRE', 'FGRF', 'FGRM', 'FREI', 'FRER', 'FRFI', 'FRFR', 'FRMI', 'FRMR') AND T1.PartNum LIKE 'KFF%' AND T1.PartNum LIKE '%000%' AND T1.PartNum NOT LIKE '%1' THEN '4'

			ELSE '-'
		END SubSectionlv2,
		CASE
			--WHEN T2.UM IS NOT NULL THEN 1
			--WHEN TranDate < @DateFrom THEN 2

			WHEN T2.TranType = 'PUR-STK' THEN 3
			WHEN T2.TranType = 'STK-MTL' AND T2.TranQty < 0 THEN 3
			WHEN T2.TranType = 'MFG-STK' THEN 3
			WHEN T2.TranType = 'STK-ASM' AND T2.TranQty < 0 THEN 3

			WHEN T2.TranType = 'ADJ-QTY' AND TranQty > 0 THEN 3
			--WHEN T2.TranType = 'STK-UKN' AND T2.TranQty < 0 THEN 3

			WHEN T2.TranType = 'STK-MTL' AND T2.TranQty >= 0 THEN 4
			WHEN T2.TranType = 'STK-STK' AND T2.TranQty < 0THEN 4
			WHEN T2.TranType = 'ADJ-QtY' AND T2.TranQty < 0 THEN 4
			--WHEN T2.TranType = 'STK-UKN' AND T2.TranQty > 0 THEN 4
			WHEN T2.TranType = 'STK-ASM' AND T2.TranQty > 0 THEN 4
		
		END ColumnLv1,
		CASE
			--WHEN T2.UM IS NOT NULL THEN 0
			--WHEN TranDate < @DateFrom THEN 1

			WHEN T2.TranType = 'PUR-STK' THEN 2
			WHEN T2.TranType = 'STK-MTL' AND T2.TranQty < 0 THEN 2
			WHEN T2.TranType = 'MFG-STK' THEN 2
			WHEN T2.TranType = 'STK-ASM' AND T2.TranQty < 0 THEN 2

			WHEN T2.TranType = 'ADJ-QTY' AND TranQty > 0 THEN 3
			--WHEN T2.TranType = 'STK-UKN' AND T2.TranQty < 0 THEN 3

			WHEN T2.TranType = 'STK-MTL' AND T2.TranQty >= 0 THEN 4
			WHEN T2.TranType = 'STK-STK' AND T2.TranQty < 0 THEN 4
			WHEN T2.TranType = 'STK-ASM' AND T2.TranQty > 0 THEN 4
			
			WHEN T2.TranType = 'ADJ-QtY' AND T2.TranQty < 0 THEN 5
			--WHEN T2.TranType = 'STK-UKN' AND T2.TranQty > 0 THEN 5
		END ColumnLv2, 
		CASE
			WHEN T2.TranDate < @DateFrom THEN 'TRUE'
			ELSE 'FALSE'
		END FlagBeginingStock,
		T2.TranDate,
		T2.TranType,
		T2.TranQty, T3.ScrapQty,
		T2.UM, T1.ProdCode, T2.AssemblySeq, T3.ResourceID, T3.LaborHedSeq, T3.LaborDtlSeq, T2.TranNum, T3.ResourceGrpID, T1.CommercialSize2, T1.CommercialCategory, T4.OpCode,
		T2.TranReference,
		CASE 
			WHEN 
				LEN(T2.TranReference) = 8 
				 AND T2.TranReference NOT LIKE '%[^0-9]%'  -- semua digit
				 AND (
					 TRY_CONVERT(date, STUFF(STUFF(T2.TranReference, 3, 0, '-'), 6, 0, '-'), 101) IS NOT NULL -- MM-DD-YYYY
					 OR
					 TRY_CONVERT(date, STUFF(STUFF(T2.TranReference, 5, 0, '-'), 3, 0, '-'), 103) IS NOT NULL -- DD-MM-YYYY
				 )
			THEN 0
			ELSE ISNULL(TRY_CAST(T2.TranReference AS INT), 0)
		END AS TranReferenceInt
	FROM Part T1
	INNER JOIN Erp.PartTran T2 ON T1.Company = T2.Company AND T1.PartNum = T2.PartNum
	LEFT JOIN Erp.LaborDtl T3 ON T1.Company = T2.Company AND T2.JobNum = T3.JobNum AND T2.AssemblySeq = T3.AssemblySeq
	LEFT JOIN Erp.JobOper T4 ON T2.Company = T4.Company AND T2.JobNum = T4.JobNum AND T2.AssemblySeq = T4.AssemblySeq
	WHERE T1.Company = @Company AND T2.TranDate <= @DateTo
),
FinalData AS (
	SELECT
		T2.DataType, 
		LEFT(T2.Section, 1) SectioNumber, 
		T2.Section, 
		T2.SubSection, 
		--T2.SubSectionLv2,
		CASE
			WHEN T2.DataType IN ('F', 'G') AND T2.TranType IN ('STK-ASM', 'STK-MTL', 'ADJ-QTY') THEN '0'
			ELSE T2.SubSectionLv2
		END SubSectionLv2,
		CASE 
			WHEN T2.FlagBeginingStock = 'TRUE' THEN '2'
			--WHEN T2.TranDate < @DateFrom THEN '2'
			--WHEN T2.TranDate >= @DateFrom THEN T2.ColumnLv1 
			ELSE T2.ColumnLv1 
		END ColumnLV1,
		CASE 
			WHEN T2.FlagBeginingStock = 'TRUE' THEN '1'
			--WHEN T2.TranDate < @DateFrom THEN '1' 
			--WHEN T2.TranDate >= @DateFrom THEN T2.ColumnLv1 
			ELSE T2.ColumnLv2
		END ColumnLV2,
		T2.ColumnLv1 Col1, 
		T2.ColumnLv2 Col2, 
		T2.TranDate,
		T2.TranNum,
		T2.PartNum, 
		T2.TranType, T2.UM, T2.AssemblySeq, 
		T2.ResourceID, 
		T2.CommercialSize2,
		T2.CommercialCategory, T2.OpCode,  T2.TranReferenceInt, 
		ISNULL(T2.TranQty, 0) Qty,
		CASE 
			WHEN T2.DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			WHEN ISNULL(T2.TranQty, 0) < 0 THEN ISNULL(T2.TranQty, 0) *-1
			ELSE ISNULL(T2.TranQty, 0)
		END QtyConvertMin, 
		CASE
			WHEN TranDate < @DateFrom AND T2.DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			WHEN TranDate < @DateFrom AND ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(T2.TranQty, 0) * -1
			WHEN TranDate < @DateFrom AND ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(T2.TranQty, 0) * -1
			WHEN TranDate < @DateFrom THEN ISNULL(TranQty, 0)
			ELSE 0.00
		END QtyBeginingStock,
		CASE 
			WHEN T2.DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			WHEN ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(T2.TranQty, 0) * -1
			WHEN ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(T2.TranQty, 0) * -1
			ELSE ISNULL(T2.TranQty, 0)
		END QtyDisplay
	FROM Mutation T2
	WHERE --T1.DataType IS NOT NULL AND  
		  T2.Section IS NOT NULL AND T2.ColumnLv1 IS NOT NULL AND 
		  --T2.DataType IN ('B')
		  (T2.DataType = 'A' AND T2.TranType IN ('PUR-STK', 'ADJ-QTY', 'STK-UKN', 'STK-MTL'))
		  OR (T2.DataType = 'B' AND T2.TranType IN ('MFG-STK', 'STK-MTL', 'ADJ-QTY', 'STK-UKN'))
		  OR (T2.DataType = 'C' AND T2.TranType IN ('STK-MTL', 'ADJ-QTY', 'STK-STK', 'PUR-STK') AND ((Section IS NOT NULL AND ColumnLv2 IS NOT NULL) ))
		  OR (T2.DataType = 'D' AND T2.TranType IN ('MFG-STK','STK-MTL', 'ADJ-QTY', 'STK-STK'))
		  OR (T2.DataType = 'E' AND ((T2.AssemblySeq = 3 AND T2.TranType IN ('MFG-STK', 'STK-MTL', 'STK-ASM')) OR T2.TranType IN ('ADJ-QTY')))
		  OR (T2.DataType = 'F' AND ((TranType IN ('MFG-STK', 'STK-MTL', 'STK-ASM') AND T2.AssemblySeq = 2) OR TranType = 'ADJ-QTY'))
		  OR (T2.DataType = 'G' AND (T2.AssemblySeq = 1 AND T2.SubSectionlv2 <> '-' OR TranType = 'ADJ-QTY'))
		  OR (T2.DataType = 'H' AND ((T2.AssemblySeq = 0 AND TranType IN ('MFG-STK', 'STK-ASM', 'STK-STK')) OR TranType = 'ADJ-QTY'))
		  OR (T2.DataType = 'I' AND ((T2.AssemblySeq = 0 AND TranType IN ('MFG-STK', 'STK-MTL', 'STK-ASM')) OR TranType = 'ADJ-QTY'))
	GROUP BY T2.DataType, T2.Section, T2.SubSection, T2.SubSectionLv2, T2.ColumnLv1, T2.ColumnLv2, T2.PartNum, T2.TranNum, T2.TranType, T2.UM, T2.AssemblySeq, T2.ResourceID, T2.CommercialSize2, T2.CommercialCategory, T2.OpCode, T2.TranReferenceInt,
			T2.TranQty, T2.ScrapQty, T2.TranDate, T2.FlagBeginingStock

	UNION ALL
	SELECT DataType, '9' SectionNuber, Section, SubSection, '5' SubSectionlv2, ColumnLv1, ColumnLv2, '' Col1, '' Col2, TranDate, '' TranNum, PartNum, '' TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt,
		ISNULL(ScrapQty, 0) Qty,   
		CASE 
			WHEN ISNULL(ScrapQty, 0) < 0 THEN ISNULL(ScrapQty, 0) * -1
			ELSE ISNULL(ScrapQty, 0)
		END QtyConvertMin, 
		0.00 QtyBeginingStock,
		CASE 
			WHEN ISNULL(ScrapQty, 0) < 0 THEN ISNULL(ScrapQty, 0) * -1
			ELSE ISNULL(ScrapQty, 0)
		END QtyDisplay
	FROM Mutation
	WHERE DataType = 'H' AND ScrapQty > 0.00 AND TranDate BETWEEN @DateFrom AND @DateTo
	GROUP BY DataType, Section, SubSection, ColumnLv1, ColumnLv2, TranDate, PartNum, TranNum, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, ScrapQty

	UNION ALL
	SELECT DataType, LEFT(Section, 1) SectioNumber, Section, SubSection, SubSectionlv2, ColumnLv1, '5' ColumnLv2, '' Col1, '' Col2, TranDate, '' TranNum, PartNum, '' TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt,
		ISNULL(ScrapQty, 0) Qty,   
		CASE 
			WHEN ISNULL(ScrapQty, 0) < 0 THEN ISNULL(ScrapQty, 0) * -1
			ELSE ISNULL(ScrapQty, 0)
		END QtyConvertMin, 
		0.00 QtyBeginingStock,
		CASE 
			WHEN ISNULL(ScrapQty, 0) < 0 THEN ISNULL(ScrapQty, 0) * -1
			ELSE ISNULL(ScrapQty, 0)
		END QtyDisplay
	FROM Mutation
	WHERE DataType IN ('D', 'E', 'F', 'G') AND ScrapQty > 0.00 AND TranDate BETWEEN @DateFrom AND @DateTo
	GROUP BY DataType, Section, SubSection, SubSectionlv2, ColumnLv1, ColumnLv2, TranDate, PartNum, TranNum, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, ScrapQty

	UNION ALL
	SELECT 'H' DataType , LEFT(Section, 1) SectioNumber, '9. Sorting' Section, SubSection, '2' SubSectionlv2, '4' ColumnLv1, '5' ColumnLv2, ColumnLv1 Col1, ColumnLv2 Col2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, 
		ISNULL(TranQty, 0) Qty,
		CASE 
			--WHEN DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			--WHEN ISNULL(TranQty, 0) < 0 THEN ISNULL(TranQty, 0) *-1
			WHEN TranType  = 'STK-STK' AND TranQty >= 0 THEN ISNULL(TranQty, 0) *-1
			ELSE ISNULL(TranQty, 0)
		END QtyConvertMin, 
		CASE
			--WHEN TranDate < @DateFrom AND DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN TranDate < @DateFrom AND ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom AND ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom THEN ISNULL(TranQty, 0)
			ELSE 0.00
		END QtyBeginingStock,
		CASE 
			--WHEN DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			ELSE ISNULL(TranQty, 0)
		END QtyDisplay
	FROM Mutation
	WHERE Section IS NOT NULL AND ColumnLv1 IS NOT NULL AND DataType = 'H' AND AssemblySeq = 0 AND TranType IN ('MFG-STK', 'STK-STK') AND SubSection IN ('4','5','6') AND SubSectionlv2 = '2' AND PartNum LIKE '%UNG%'
	GROUP BY DataType, Section, SubSection, SubSectionlv2, ColumnLv1, ColumnLv2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, TranQty

		UNION ALL
	SELECT 'I' DataType , '10' SectioNumber, '10. Biscuit' Section, SubSection, '-' SubSectionlv2, '3' ColumnLv1, '2' ColumnLv2, ColumnLv1 Col1, ColumnLv2 Col2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, 
		ISNULL(TranQty, 0) Qty,
		CASE 
			--WHEN DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			--WHEN ISNULL(TranQty, 0) < 0 THEN ISNULL(TranQty, 0) *-1
			WHEN TranType  = 'STK-STK' AND TranQty >= 0 THEN ISNULL(TranQty, 0) *-1
			ELSE ISNULL(TranQty, 0)
		END QtyConvertMin, 
		CASE
			--WHEN TranDate < @DateFrom AND DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN TranDate < @DateFrom AND ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom AND ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom THEN ISNULL(TranQty, 0)
			ELSE 0.00
		END QtyBeginingStock,
		CASE 
			--WHEN DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			ELSE ISNULL(TranQty, 0)
		END QtyDisplay
	FROM Mutation
	WHERE Section IS NOT NULL AND ColumnLv1 IS NOT NULL AND DataType = 'H' AND AssemblySeq = 0 AND TranType IN ('MFG-STK', 'STK-STK') AND SubSection IN ('4','5','6') AND SubSectionlv2 = '2' AND PartNum LIKE '%UNG%'
	GROUP BY DataType, Section, SubSection, ColumnLv1, ColumnLv2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, TranQty
	
	UNION ALL 
	SELECT 'I' DataType , '10' SectioNumber, '10. Biscuit' Section, SubSection, '-' SubSectionlv2, ColumnLv1, ColumnLv2, ColumnLv1 Col1, ColumnLv2 Col2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, 
		ISNULL(TranQty, 0) Qty,
		CASE 
			--WHEN DataType = 'D' AND T2.ColumnLv1 = '3' AND T2.ColumnLv2 = '2' THEN ISNULL(T2.TranReferenceInt, 0)
			WHEN ISNULL(TranQty, 0) < 0 THEN ISNULL(TranQty, 0) *-1
			--WHEN TranType  = 'STK-STK' AND TranQty >= 0 THEN ISNULL(TranQty, 0) *-1
			ELSE ISNULL(TranQty, 0)
		END QtyConvertMin, 
		CASE
			--WHEN TranDate < @DateFrom AND DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN TranDate < @DateFrom AND ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom AND ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			WHEN TranDate < @DateFrom THEN ISNULL(TranQty, 0)
			ELSE 0.00
		END QtyBeginingStock,
		CASE 
			--WHEN DataType = 'D' AND ColumnLv1 = '3' AND ColumnLv2 = '2' THEN ISNULL(TranReferenceInt, 0)
			WHEN ColumnLv1 = 3 AND TranQty < 0  THEN ISNULL(TranQty, 0) * -1
			WHEN ColumnLv2 = 4 AND TranQty >= 0 THEN ISNULL(TranQty, 0) * -1
			ELSE ISNULL(TranQty, 0)
		END QtyDisplay
	FROM Mutation
	WHERE Section IS NOT NULL AND ColumnLv1 IS NOT NULL AND DataType = 'H' AND AssemblySeq = 0 AND TranType IN ('STK-STK', 'ADJ-QTY') AND SubSection IN ('4','5','6') AND SubSectionlv2 = '2' AND PartNum LIKE '%UNG%'
	GROUP BY DataType, Section, SubSection, SubSectionlv2, ColumnLv1, ColumnLv2, TranDate, TranNum, PartNum, TranType, UM, AssemblySeq, ResourceID, CommercialSize2, CommercialCategory, OpCode, TranReferenceInt, TranQty
)

	
--SELECT * FROM Mutation
--WHERE DataType = 'A' --AND SubSection LIKE '%3%' --AND SubSectionlv2 = 3 --AND ColumnLv2 = 2
--		--AND SubSection IN ('4', '5', '6') --AND ColumnLV2 IN ('5')
--		--AND PartNum LIKE '%UNG%'--AND SubSection = '4'
--ORDER BY Section, SubSection, SubSectionlv2,  ColumnLv1, ColumnLv2

--SELECT * FROM BaseData
----WHERE DataType = 'D'
--WHERE DataType IN ('A', 'B', 'C','D', 'E', 'H', 'I') OR( (DataType IN ('F', 'G') AND RowStatus <> 0))
--ORDER BY
--	DataType, 
--    Section, 
--    SubSection, 
--    SubSectionLv2, 
--    ColumnLv1, 
--    ColumnLv2

SELECT 
	T1.DataType, T1.Section, T1.SubSection,
	--CASE 
	--	WHEN (T1.DataType IN ('F', 'G') AND T2.TranType <> 'ADJ-QTY') OR (T1.DataType IN ('F', 'G') AND T1.SubSectionLv2 <> '-') THEN CONCAT(T1.SubSectionLv2 ,' (', SUBSTRING(T1.SubSection, 6, 50), ')')
	--	ELSE T1.SubSectionlv2
	--END  SubSectionlv2,
	--CASE
	--	WHEN T2.DataType IN ('F', 'G') AND T2.SubSectionlv2 = '-' THEN CONCAT('0.', SUBSTRING(T1.SubSection, 3,50), ' Adjusment')
	--	ELSE T1.SubSectionlv2
	--END SubSectionLv2,
	T1.SubSectionLv2, 
	T1.ColumnLv1, T1.ColumnLv2, 
	T2.PartNum, T2.UM,
	T2.TranType,
	T2.AssemblySeq, T2.ResourceID, T2.OpCode, T2.CommercialCategory, 
	ISNULL(T2.Qty, 0) Qty, 
	ISNULL(T2.QtyConvertMin, 0) QtyConvertMin,
	ISNULL(T2.QtyBeginingStock, 0) QtyBeginingStock,
	ISNULL(T2.QtyDisplay, 0) QtyDisplay
FROM BaseData T1
LEFT JOIN FinalData T2 
		ON T1.DataType = T2.DataType 
			AND T1.Section = T2.Section 
			AND LEFT(T1.SubSection, 1) = T2.SubSection
			AND LEFT(T1.SubSectionLv2, 1) = T2.SubSectionLv2
			AND LEFT(T1.ColumnLv1, 1) = T2.ColumnLv1 
			AND LEFT(T1.ColumnLv2, 1) = T2.ColumnLv2
--WHERE T1.DataType IN ('H') AND LEFT(T1.SubSection, 1) = 4
--WHERE T1.DataType IN ('C') --AND T1.Section LIKE ('%Glaze Prod%')
--AND TranType = 'ADJ-QTY'
--WHERE T1.DataType = 'I' AND T1.SubSection LIKE ('%Irregular%') --AND T2.ColumnLv2 = '3'

WHERE T1.DataType IN ('A', 'B', 'C','D', 'E', 'H') OR( (T1.DataType IN ('F', 'G') AND T1.RowStatus <> 0)) OR (T1.DataType IN ('I') AND T1.SubSection LIKE ('%Irregular%'))
ORDER BY T1.DataType, T1.Section, T1.SubSection, T1.SubSectionLv2, T1.ColumnLv1, T1.ColumnLv2