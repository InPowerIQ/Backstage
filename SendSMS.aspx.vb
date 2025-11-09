''====================================================================
'' Purpose : To send SMS from Nutrition and Academic Appointment screen.
''====================================================================
''
''   Who         When           Purpose
''--------       -------        --------------------------------------- 
''
'' Balkis       14-Jun-2017     Initial
''----------------------------------------------------------------------
Imports Twilio
Imports Twilio.Types
Imports Twilio.Rest.Api.V2010.Account


Partial Class SendSMS
    Inherits System.Web.UI.Page

    Protected Sub SendSMS_Load(sender As Object, e As System.EventArgs) Handles Me.Load


        Dim l_recipient_Cell As String = "+1" & Request.Params.Get("RECIPIENT_CELL")
        Dim l_sms As String = Request.Params.Get("SMS")

        Dim accSID As String = "0000000"
        Dim auToken As String = "0000000"
        TwilioClient.Init(accSID, auToken)

        Try
            MessageResource.Create([to]:=New PhoneNumber(l_recipient_Cell), from:=New PhoneNumber("+14159153343"), body:=l_sms)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type='text/javascript'>showErrorMsg();</script>", False)
        End Try
    End Sub
End Class
