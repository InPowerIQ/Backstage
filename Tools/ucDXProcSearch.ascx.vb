'================================================================================================================================
' Purpose : Added DX Code and Procedure code description in customer service tab

'   Who                 When                What
'' --------             -------             -------
'' Priyadharshini P,
''  Suganya R           21-Jan-2020         Intial
''
'' Priyadharshini P     22-Jan-2020         Increased the dropdown width for rcbProcCode.
''
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucDXProcSearch
    Inherits System.Web.UI.UserControl

    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

    End Sub

End Class
