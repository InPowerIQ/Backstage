'' Purpose : To check occurence using CheckOccurence Web Service from Oracle pl/sql block
'' ----------------------------------------------------------------------------
''  Who           When          What
''  -------      ----------    -----------------------------------------------------------------
''  Santhi        06-19-2019    Initial
Imports System.Linq
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
' <System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsRecurrence
    Inherits System.Web.Services.WebService

    <WebMethod()>
    Public Function CheckOccurrence(ByVal rec_rule As String, ByVal recur_date As String) As String
        Dim occur_count As Integer
        Dim rrule As RecurrenceRule
        RecurrenceRule.TryParse(rec_rule, rrule)

        rrule.Range.Start = CDate(recur_date)
        If rrule.Occurrences.Count > 0 Then
            For Each occDate In rrule.Occurrences
                If occDate = CDate(recur_date) Then
                    occur_count = 1
                    Exit For
                End If
            Next
        End If

        If occur_count > 0 Then
            Return "SUCCESS"
        Else
            Return "NO_SURVEY"
        End If
    End Function

End Class