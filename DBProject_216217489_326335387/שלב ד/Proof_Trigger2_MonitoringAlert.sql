-- ====================================================================
-- Proof_Trigger2_MonitoringAlert.sql: הוכחה שטריגר 2 עובד
-- ====================================================================
-- מה הקובץ עושה
--   מכניס תוצאה חריגה ומראה שנפתחה התראה
--   ואז מתקן אותה לתקינה ומראה שההתראה נסגרה
-- שימו לב
--   מריצים פעם אחת בלבד
--   בהרצה שנייה תהיה שגיאת כפילות, כי לבדיקה הזו כבר יש תוצאה
-- ====================================================================

-- Proof for Trigger 2 (trg_monitoring_result_alert). Run after Main1_LabMonitoringRun.sql.
-- Uses the first scheduled automatic test of the last prescription that received an automatic order.

-- 1. The lab performs the test.
-- המעבדה מבצעת את הבדיקה: מעדכנים שהיא הושלמה, מתי ועל ידי מי
UPDATE labtest
SET status = 'Completed',
    startedat = scheduledat,
    completedat = scheduledat + interval '2 hours',
    technicianid = (SELECT min(technicianid) FROM labtechnician)
WHERE labtestid = (
    SELECT min(l.labtestid)
    FROM labtest l JOIN testorder o ON o.orderid = l.orderid
    WHERE o.prescriptioncode = (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')
      AND l.status = 'Scheduled');

-- 2. An abnormal result arrives (25% above the highest value ever measured for this test):
--    INSERT fires the trigger, which opens an alert and flags the prescription.
-- INSERT: מכניס תוצאה חריגה
-- הפקודה הזו מפעילה את הטריגר
INSERT INTO testresult (numericvalue, unit, resultedat, isabnormal, labtestid)
SELECT round(1.25 * (SELECT max(r2.numericvalue) FROM testresult r2
                     JOIN labtest l2 ON l2.labtestid = r2.labtestid
                     WHERE l2.testtypeid = l.testtypeid), 3),
       NULL, l.completedat + interval '1 hour', true, l.labtestid
FROM labtest l JOIN testorder o ON o.orderid = l.orderid
WHERE o.prescriptioncode = (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring')
  AND l.status = 'Completed'
ORDER BY l.labtestid
LIMIT 1;

-- 3. The alert and the review flag.
-- מציג את ההתראה שנפתחה ואת הסימון לבדיקת רוקח
SELECT a.alertid, a.severity, a.status, a.prescriptioncode, pr.status AS prescription_status,
       pr.reviewrequired, a.message
FROM labalert a JOIN prescription pr ON pr.prescriptioncode = a.prescriptioncode
WHERE a.prescriptioncode = (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- 4. The lab corrects the result to a normal value (the median of normal results for this test):
--    UPDATE fires the trigger, which resolves the alert and clears the review flag.
-- UPDATE: מתקן את התוצאה לערך תקין
-- גם הפקודה הזו מפעילה את הטריגר, והפעם הוא סוגר את ההתראה
UPDATE testresult r
SET isabnormal = false,
    numericvalue = (SELECT percentile_disc(0.5) WITHIN GROUP (ORDER BY r2.numericvalue)
                    FROM testresult r2 JOIN labtest l2 ON l2.labtestid = r2.labtestid
                    WHERE l2.testtypeid = l.testtypeid AND NOT r2.isabnormal)
FROM labtest l JOIN testorder o ON o.orderid = l.orderid
WHERE r.labtestid = l.labtestid
  AND o.prescriptioncode = (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- 5. After the correction.
-- המצב אחרי התיקון: ההתראה סגורה והסימון ירד
SELECT a.alertid, a.severity, a.status, a.acknowledgedat IS NOT NULL AS has_ack_time,
       pr.reviewrequired
FROM labalert a JOIN prescription pr ON pr.prescriptioncode = a.prescriptioncode
WHERE a.prescriptioncode = (SELECT max(prescriptioncode) FROM testorder WHERE ordersource = 'AutoMonitoring');

-- 6. An ordinary lab result (no prescription behind the order) is ignored by the trigger.
-- מוודא שרק ההתראות של תוכנית ראשית 1 ושל הקובץ הזה מקושרות למרשם, ובדיקות רגילות לא יצרו התראות
SELECT count(*) AS alerts_linked_to_prescriptions FROM labalert WHERE prescriptioncode IS NOT NULL;
