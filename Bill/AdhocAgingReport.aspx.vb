'================================================================================================================================
''  Who                    When                 What  
'' ----------              --------------       ----------------------------
'' Rubina A                19-April-2019        Initial
'' 
'' Sathish Kumar S         25-Oct-2019          Added Company Name combobox and showed all groups for groupcombobox

'================================================================================================================================

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class PM_AdhocAgingReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbAdhocGroups As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbAdhocGroups.OnClientSelectedIndexChanged = "rcbAdhocGroups_OnClientSelectedIndexChanged"
        rcbAdhocGroups.OnClientDropDownClosed = "rcbAdhocGroups_OnClientDropDownClosed"
        rcbAdhocGroups.EmptyMessage = "All Groups"
        rcbAdhocGroups.TabIndex = 4
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbGenAdhocAgingReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrouplist(ByVal sortExpression As String, ByVal filterexpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Grouplist)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGroupList As New OracleDataAdapter
        Dim dsGroupList As New DataSet()
        Dim GroupLists As New System.Collections.Generic.List(Of Grouplist)
        Dim l_Grouplist As Grouplist
        Dim query As String
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Grouplist = New Grouplist
            l_Grouplist.ErrMsg = "Session Expired"
            GroupLists.Add(l_Grouplist)
            Return GroupLists
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        For Each expression As GridFilterExpression In filterexpList
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_num", sortExpression)

        Try
            query = " SELECT " &
                          " g.grp_id " &
                          " ,g.grp_num " &
                          " ,g.name " &
                    " FROM " &
                          " groups g " &
                    " WHERE " &
                          " 1=1 " & l_filterExpression.ToUpper &
            sortExpression

            cmd = New OracleCommand(query, con)
            daGroupList.SelectCommand = cmd
            daGroupList.Fill(dsGroupList)

            For Each GrpList As DataRow In dsGroupList.Tables(0).Rows
                l_Grouplist = New Grouplist
                l_Grouplist.grp_id = GrpList("grp_id").ToString
                l_Grouplist.grp_num = GrpList("grp_num").ToString
                l_Grouplist.name = GrpList("name").ToString
                l_Grouplist.ErrMsg = "SUCCESS"
                GroupLists.Add(l_Grouplist)
            Next
        Catch ex As Exception
            l_Grouplist = New Grouplist
            l_Grouplist.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GroupLists.Add(l_Grouplist)
        Finally
            dsGroupList.Clear()
            daGroupList.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try
        Return GroupLists
    End Function
    Public Class Grouplist
        Private _grp_id As String
        Private _grp_num As String
        Private _name As String
        Private _ErrMsg As String
        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAdhocAgingRpt(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AdhocAgingReport", paramList, "xlsx")
        Return OutFileName
    End Function

    Private Sub rbFile_Click(sender As Object, e As EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
