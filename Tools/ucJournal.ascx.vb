'========================================================================
' Purpose : To view the Journal for Provider,Address and Network
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya          29-Apr-2015             Initial
''  
''Anupriya           13-Oct-2015             Removed ConnectionString
''
''Malathy.S          30-Jun-2016             Added Grid_Created() event   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Partial Class Tools_ucJournal
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim journal As New OracleConnection
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        journal.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rgProviderJournal.DataBind()
        rgAddressJournal.DataBind()
        rgNetworkJournal.DataBind()

    End Sub
End Class
