''========================================================================
'' Purpose : To View the Imported covid claim file
''
'' Who                          When                      Purpose
''-------------              ----------             --------------------
''Nivetha P                 27-Oct-2021             Initial
''
''Nivetha P                 05-Nov-2021             Fixed the issue while binding empty grid
''
''Nivetha P                 09-Nov-2021             To add refresh and filter functionality
''
''Nivetha P                 17-Nov-2021             Fixed the issue while downloading the file in View link
''
''Nivetha P                 16-Nov-2021             To show the error while importing covid claim data
''=====================================================================================================


Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Configuration
Partial Class PM_CovidTestBatches
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBatchDetails(ByVal pageIndex As String, ByVal pagesize As String, ByVal sortExp As String, ByVal filterExpressionsAsSQL As String) As System.Collections.Generic.IList(Of Batches)
        Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
        Dim cmd As New OracleCommand
        Dim daBatches As New OracleDataAdapter
        Dim dsBatches As New DataSet
        Dim query As String
        Dim ErrMsg As New OracleParameter
        Dim BatchesList As New System.Collections.Generic.List(Of Batches)
        Dim Batches As New Batches
        Dim fromRecNo, toRecNo As Integer


        fromRecNo = (pageIndex * pagesize) + 1
        toRecNo = fromRecNo + pagesize - 1

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " ImportDate DESC ", sortExp)


        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                " SELECT  " &
                         " cbc.cov_clm_bch_id                                                      BchId " &
                         " , TO_CHAR( cbc.import_date, 'MM-dd-YYYY  HH:MI:SS AM' )                 ImpDate " &
                         " , cbc.import_date                                                       ImportDate " &
                         " , hc.hc_name                                                            HcName " &
                         " , pm_pkg.get_resource_name ( pm.pm_res_id )                             ProviderName " &
                         " , cbc.dx_code                                                           DxCode " &
                         "  , g.name							                                      GrpName " &
                         "  , g.grp_num						                                      GrpNum " &
                         "  , ( SELECT COUNT(*) FROM edi_med_external eme WHERE eme.cov_clm_bch_id = cbc.cov_clm_bch_id )                    MedCnt" &
                         "  , ( SELECT COUNT(*) FROM amd_claim_hdrs ach  WHERE  ach.cov_clm_bch_id = cbc.cov_clm_bch_id  )              ClmCnt " &
                         "  , ( SELECT att_id FROM attachments WHERE cov_clm_bch_id = cbc.cov_clm_bch_id  )          att_id " &
                         "  , cbc.username                                                             UserName " &
                         "  , REPLACE(cbc.load_msg, CHR(10),'<br>')                                                             LoadMsg " &
                    " FROM " &
                         "  covid_claim_batches     cbc " &
                         "  JOIN health_centers     hc      ON ( cbc.hc_id = hc.hc_id ) " &
                         "  JOIN groups		   g	   ON ( g.grp_id = hc.grp_id ) " &
                         "  JOIN pm_resources       pm      ON ( pm.pm_res_id = cbc.pm_res_id ) " &
                   " ) q WHERE 1=1 " & filterExpressionsAsSQL.ToUpper &
                         " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daBatches.SelectCommand = cmd
            daBatches.Fill(dsBatches)

            For Each drBatches As DataRow In dsBatches.Tables(0).Rows
                Batches = New Batches
                Batches.BchId = drBatches("BchId").ToString
                Batches.ImpDate = drBatches("ImpDate").ToString
                Batches.HcName = drBatches("HcName").ToString
                Batches.ProviderName = drBatches("ProviderName").ToString
                Batches.DxCode = drBatches("DxCode").ToString
                Batches.GrpName = drBatches("GrpName").ToString
                Batches.GrpNum = drBatches("GrpNum").ToString
                Batches.MedCnt = drBatches("MedCnt").ToString
                Batches.ClmCnt = drBatches("ClmCnt").ToString
                Batches.UserName = drBatches("UserName").ToString
                Batches.LoadMsg = drBatches("LoadMsg").ToString
                Batches.AttId = drBatches("att_id").ToString
                Batches.rowCount = drBatches("rows_count").ToString
                Batches.ErrMsg = "SUCCESS"
                BatchesList.Add(Batches)
            Next

        Catch ex As Exception
            Batches = New Batches
            BatchesList.Add(Batches)
        Finally
            dsBatches.Clear()
            daBatches.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BatchesList

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBatchError(ByVal BchId As Int32, ByVal pageIndex As String, ByVal pagesize As String, ByVal sortExp As String) As System.Collections.Generic.IList(Of BatchErrors)
        Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
        Dim cmd As New OracleCommand
        Dim daError As New OracleDataAdapter
        Dim dsError As New DataSet
        Dim l_constr As New ConnString
        Dim BatchError As New BatchErrors
        Dim query As String
        Dim ErrorList As New System.Collections.Generic.List(Of BatchErrors)
        Dim fromRecNo, toRecNo As Integer


        fromRecNo = (pageIndex * pagesize) + 1
        toRecNo = fromRecNo + pagesize - 1

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " ErrorDescription ", sortExp)

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                         " SELECT " &
                                                 "  ecbe.error_description  ErrorDescription " &
                                         " FROM " &
                                                 "  covid_claim_batches			ccb " &
                                                 "  JOIN external_claim_batches		ecb	ON ( ecb.ext_clm_bch_id = ccb.ext_clm_bch_id ) " &
                                                 "  JOIN external_clm_batch_errors	ecbe	ON ( ecbe.ext_clm_bch_id  = ecb.ext_clm_bch_id) " &
                                         " WHERE" &
                                                  "  ccb.cov_clm_bch_id  = " & BchId &
                                       " ) q " &
                          " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            daError.SelectCommand = cmd
            daError.Fill(dsError)
            If dsError.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In dsError.Tables(0).Rows
                    BatchError = New BatchErrors
                    BatchError.ErrorDescription = dr("ErrorDescription").ToString
                    BatchError.rowCount = dr("rows_count").ToString
                    BatchError.ErrMsg = "SUCCESS"
                    ErrorList.Add(BatchError)
                Next
            Else
                BatchError = New BatchErrors
                BatchError.ErrMsg = "NO RECORD"
                ErrorList.Add(BatchError)
            End If
        Catch ex As Exception
            BatchError = New BatchErrors
            BatchError.ErrMsg = ex.Message.Replace("""", "'")
            ErrorList.Add(BatchError)
        Finally
            dsError.Clear()
            daError.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ErrorList
    End Function

    Public Class Batches
        Private _BchId As String
        Private _ImpDate As String
        Private _HcName As String
        Private _ProviderName As String
        Private _DxCode As String
        Private _GrpName As String
        Private _GrpNum As String
        Private _MedCnt As String
        Private _ClmCnt As String
        Private _AttId As String
        Private _rowCount As String
        Private _UserName As String
        Private _LoadMsg As String
        Private _ErrMsg As String


        Public Property BchId() As String
            Get
                Return Me._BchId
            End Get
            Set(ByVal value As String)
                If Me._BchId <> value Then
                    Me._BchId = value
                End If
            End Set
        End Property
        Public Property ImpDate() As String
            Get
                Return Me._ImpDate
            End Get
            Set(ByVal value As String)
                If Me._ImpDate <> value Then
                    Me._ImpDate = value
                End If
            End Set
        End Property
        Public Property HcName() As String
            Get
                Return Me._HcName
            End Get
            Set(ByVal value As String)
                If Me._HcName <> value Then
                    Me._HcName = value
                End If
            End Set
        End Property

        Public Property ProviderName() As String
            Get
                Return Me._ProviderName
            End Get
            Set(ByVal value As String)
                If Me._ProviderName <> value Then
                    Me._ProviderName = value
                End If
            End Set
        End Property
        Public Property DxCode() As String
            Get
                Return Me._DxCode
            End Get
            Set(ByVal value As String)
                If Me._DxCode <> value Then
                    Me._DxCode = value
                End If
            End Set
        End Property
        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property
        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property MedCnt() As String
            Get
                Return Me._MedCnt
            End Get
            Set(ByVal value As String)
                If Me._MedCnt <> value Then
                    Me._MedCnt = value
                End If
            End Set
        End Property

        Public Property ClmCnt() As String
            Get
                Return Me._ClmCnt
            End Get
            Set(ByVal value As String)
                If Me._ClmCnt <> value Then
                    Me._ClmCnt = value
                End If
            End Set
        End Property

        Public Property AttId() As String
            Get
                Return Me._AttId
            End Get
            Set(ByVal value As String)
                If Me._AttId <> value Then
                    Me._AttId = value
                End If
            End Set
        End Property

        Public Property rowCount() As String
            Get
                Return Me._rowCount
            End Get
            Set(ByVal value As String)
                If Me._rowCount <> value Then
                    Me._rowCount = value
                End If
            End Set
        End Property
        Public Property UserName() As String
            Get
                Return Me._UserName
            End Get
            Set(ByVal value As String)
                If Me._UserName <> value Then
                    Me._UserName = value
                End If
            End Set
        End Property
        Public Property LoadMsg() As String
            Get
                Return Me._LoadMsg
            End Get
            Set(ByVal value As String)
                If Me._LoadMsg <> value Then
                    Me._LoadMsg = value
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

    Public Class BatchErrors
        Private _ErrorDescription As String
        Private _rowCount As String
        Private _ErrMsg As String

        Public Property ErrorDescription() As String
            Get
                Return Me._ErrorDescription
            End Get
            Set(ByVal value As String)
                If Me._ErrorDescription <> value Then
                    Me._ErrorDescription = value
                End If
            End Set
        End Property
        Public Property rowCount() As String
            Get
                Return Me._rowCount
            End Get
            Set(ByVal value As String)
                If Me._rowCount <> value Then
                    Me._rowCount = value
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
    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        Report.ShowBlobDirFile(hfAttId.Value)
    End Sub

End Class
