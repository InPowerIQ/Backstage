'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To View the Schedule for the Payroll cycles
''
'' ===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shhaithya        25-May-2015     Initial
'' Shahithya        25-May-2015     User Control for Displaying Schedule Based on Payroll Cycles
'' Balkis           19-Aug-2016     Add Insert, Update and delete for payroll schedule
''                                  Remove calendar as per Jambu advise.
''
'' Santhi           08-MAy-2017     Call rgPaySched_OnGridCreated function in getPaySchSuccess function.
''
'' Santhi           20-Jul-2017     Increase the RadWindow(rwPayrolSchedule) height in rgPaySched_OnGridCreated function.
''
'' M.Ushanandhini   31-Oct-2017     To comment the rgPaySched_OnGridCreated function 
''
'' M.Ushanandhini   01-Nov-2017     To show more records in rgPaySched Radwindow 
''
'' M.Ushanandhini   12-Dec-2017     To implement Batchedit and MultiDelete in rgPaySched Grid
''
'' Saranya.A        25-Jun-2018     To show 26 records in rwPayrolSchedule Radwindow
''
'' Kavitha N        17-Sep-2020     Changed rwPayrolSchedule height .
''
'' Kavitha N        25-Sep-2020      Added close button in rwPayrolSchedule.
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_ucPlanPayrollSchedule
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))
    End Sub
End Class
