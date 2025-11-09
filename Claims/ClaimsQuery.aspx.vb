'=====================================================================
'' Purpose : To get the Claims and that details 
''
'' Dependent Pages :
''      ucExecuteNote.ascx                      - To show Execute notes
''      ucNotes.ascx                            - Notes
''      ucClmHistoryView                        - To show the claim history
''      ucClaimsEntry.ascx                      - To redirect to claim entry page 
''      ucAccumulatorQuery                      - To show accumulator details
''      ucAttachment                            - To show attachments
''      ucClaimQury                             - To Claims Query 


''
''   Who                         When              Purpose
'' ---------                 -----------       ---------------
'' Malathy                      16-Jul-2015        Initial 
'' 
'' Malathy                      27-May-2016         Pwhere value added for unpaid claims status summary page.
''
'' Malathy                      03-Aug-2016         New parameter added for Call this page from Claims Entry audit screen
''
'' Nandhinidevi                 13-sep-2016         Added Stylesheet
''
'' Vijayalakshmi.R.S            12-Dec-2016         Added Loading panel for ucClientAttachment.
''
'' Malathy                      26-Dec-2016         Removed DOS From parameter
''
'' Vijayalakshmi.R.S            11-Jan-2017         Removed Loading panel for btnNotes.
''
'' Anusha S                     06-May-2020         Added hfDefaulttoTrdx hidden field for Rdf-Trdx conversion(eob_trial)
'---------------------------------------------------------------------------------------
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services

Partial Class Claims_ClaimsQuery
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        'If Request("FormValue") IsNot Nothing Then
        '    TryCast(ucClaimQuery.FindControl("hfPatientPtyId"), HiddenField).Value = Request("FormValue")
        'End If

        If Request("FormValue") IsNot Nothing Then
            Dim value As String() = Request("FormValue").Split("|")
            Dim count As Integer = value.Length

            If count = "2" Then
                If value(0) = "PWHERE" Then
                    TryCast(ucClaimQuery.FindControl("hfPWhere"), HiddenField).Value = value(1)
                ElseIf value(0) = "PTYID" Then
                    TryCast(ucClaimQuery.FindControl("hfPatientPtyId"), HiddenField).Value = value(1)
                End If
            End If

        End If
        TryCast(ucClaimQuery.FindControl("hfDefaultToTrdx"), HiddenField).Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
