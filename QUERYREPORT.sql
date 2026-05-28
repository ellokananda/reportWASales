	WITH current_week AS (
	    SELECT fsw_pekan
	    FROM gs_bookmonth_week
	    WHERE CAST(GETDATE() AS DATE)
	          BETWEEN fsw_start_date AND fsw_end_date
	),
	
	route_today AS (
	    SELECT DISTINCT fr.kodecabang,fr.SLSNO, fr.CUSTNO
	    FROM frute fr
	    CROSS JOIN current_week cw
	    WHERE
--	    fr.KODECABANG = '175' and

	    CASE DATEPART(WEEKDAY, GETDATE())
	        WHEN 2 THEN fr.H1
	        WHEN 3 THEN fr.H2
	        WHEN 4 THEN fr.H3
	        WHEN 5 THEN fr.H4
	        WHEN 6 THEN fr.H5
	        WHEN 7 THEN fr.H6
	        WHEN 1 THEN fr.H7
	    END = 'Y'
	
	    AND (
	        (cw.fsw_pekan = 1 AND fr.M1 = 'Y') OR
	        (cw.fsw_pekan = 2 AND fr.M2 = 'Y') OR
	        (cw.fsw_pekan = 3 AND fr.M3 = 'Y') OR
	        (cw.fsw_pekan = 4 AND fr.M4 = 'Y')
	    )
	)
	
	SELECT
	    x.*,
	
	    ROUND(
	        (x.TOTALEC * 100.0)
	        /
	        NULLIF(x.TOTALCALL, 0),
	        2
	    ) AS PERSENEC,
	    
	    ROUND(
	    ((x.ROUTE + x.NONROUTE) * 100.0)
	    /
	    NULLIF(x.TOTALCALL, 0),
	    2
	) AS PERSENCALL
	FROM (
	    SELECT 
	    rpt.bid as BRANCHID,
	    rpt.BNAME as BRANCHNAME,
	        rpt.MUID AS SALESID,
	        s.slsname AS SALESNAME,
	        (
            SELECT COUNT(DISTINCT rt.CUSTNO)
            FROM route_today rt
            WHERE rt.SLSNO = rpt.MUID
            AND rt.kodecabang = rpt.bid
        ) AS TOTALCALL,
	
	        SUM(
	            CASE 
	                WHEN flag_pjp = 'R' and flag_activity = 'Y'
	                 AND CAST(tanggal AS DATE) = CAST(GETDATE() AS DATE)
	                THEN 1 
	                ELSE 0 
	            END
	        ) AS ROUTE,
	
	        SUM(
	            CASE 
	                WHEN flag_pjp = 'N' and flag_activity = 'Y'
	                 AND CAST(tanggal AS DATE) = CAST(GETDATE() AS DATE)
	                THEN 1 
	                ELSE 0 
	            END
	        ) AS NONROUTE,
	
	        SUM(
	            CASE 
	                WHEN flag_ec = 'Y' and flag_activity = 'Y'
	                 AND CAST(tanggal AS DATE) = CAST(GETDATE() AS DATE)
	                THEN 1 
	                ELSE 0 
	            END
	        ) AS TOTALEC,
	
	        SUM(
	            CASE 
	                WHEN flag_ec = 'N' and flag_activity = 'Y'
	                 AND CAST(tanggal AS DATE) = CAST(GETDATE() AS DATE)
	                THEN 1 
	                ELSE 0 
	            END
	        ) AS TOTALNONEC,
	
	           (
    SELECT SUM(
        COALESCE(
            TRY_CAST(r2.order_val AS DECIMAL(18,2)),
            0
        )
    )
    FROM rpt_visit_an_h r2
    WHERE r2.MUID = rpt.MUID
--    AND r2.bid = rpt.bid
    AND r2.bid = rpt.bid
    AND CAST(r2.tanggal AS DATE) = CAST(GETDATE() AS DATE)
) AS TOTALAMOUNT,

        (
    SELECT SUM(
        COALESCE(
            TRY_CAST(r3.order_val AS DECIMAL(18,2)),
            0
        )
    )
    FROM rpt_visit_an_h r3
    WHERE r3.MUID = rpt.MUID
    AND r3.bid = rpt.bid
    AND MONTH(r3.tanggal) = MONTH(GETDATE())
    AND YEAR(r3.tanggal) = YEAR(GETDATE())
) AS TOTALAMOUNTBULAN
	
	    FROM rpt_visit_an_h rpt
	    left JOIN fsalesman s 
	        ON s.slsno = rpt.muid
--	     WHERE rpt.BID = '240' and CAST(rpt.tanggal AS DATE) = CAST(GETDATE() AS DATE) --query ini untuk 1 distri, kalo nonaktif nanti tampil all distri
	        WHERE CAST(rpt.tanggal AS DATE) = CAST(GETDATE() AS DATE)
	    GROUP BY 
	    rpt.bid,
	    rpt.BNAME,
	        rpt.MUID,
	        s.slsname
	) x ORDER BY x.SALESID ASC;
	
	
