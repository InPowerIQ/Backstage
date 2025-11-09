'===========================================================================
'' Purpose: To Preview the Seats
''==========================================================================
''This user control is being called from the following page :
''
'' Page Name                        Menu Name              Created By
'' -------------------------------------------------------------------------
'' ADSGeneralLists.aspx             Athletic               Rubina A                         

''===========================================================================

'' Modification History :
''
''   Who                    When                 What  
'' -------------------------------------------------------------------------
''  Rubina A               13-Mar-2019           Initial
'' , Poorna K              
''==========================================================================

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI

Public Class Tools_ucFlight
    Inherits System.Web.UI.UserControl
    Dim tblDet, tblOutLeftDet, tblOutRightDet As HtmlTable

    Public Sub BindFlight()
        Dim query As String = ""
        Dim prevRow As String = ""
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " SELECT " &
                        " tsd.row_seq " &
                        " , tsd.allow_flag " &
                        " , tsd.image_type " &
                        " , tsd.seat_row " &
                        " , tsd.seat_col " &
                        " , tsd.image_width " &
                        " , tsd.image_height " &
                        " , tsd.padding_left " &
                        " , tsd.padding_right " &
                        " , tsd.padding_top " &
                        " , tsd.padding_bottom " &
                        " , tsd.section " &
                        " , tsd.external_left_image " &
                        " , tsd.external_right_image " &
                        " , tsd.external_image_width " &
                        " , tsd.external_image_height " &
                        " , DECODE(tsd.image_type, 'EXIT-LEFT', 'leftExit.jpg', 'EXIT-RIGHT', 'rightExit.jpg', 'GALLEY', 'galley.png', 'GALLEY-WIDE', 'galleyWide.png', 'LAVATORY', 'lavatory.png', " &
                                " 'SEAT-A', 'seatA.png', 'SEAT-B', 'seatB.png', 'SEAT-C', 'seatC.png', 'SEAT-D', 'seatD.png', 'SEAT-E', 'seatE.png', 'SEAT-F', 'seatF.png', " &
                                " 'SEAT-G', 'seatG.png', 'SEAT-H', 'seatH.png', 'SEAT-J', 'seatJ.png', 'SEAT-BUS', 'seatBus.png', 'DRIVER', 'Driver.png', " &
                                " 'SPACE', 'Space.png', NULL ) image_url " &
                        ", DECODE(tsd.external_left_image, 'TOP-WING-LEFT', 'TopWingLeft.jpg', 'RECTANGLE', 'Rectangle.jpg', 'BOTTOM-WING-LEFT', 'BottomWingLeft.jpg', 'WHITERECTANGLE', 'WhiteRectangle.jpg', 'BUS-WHEEL', 'BusWheel.png', NULL ) ext_left_image_url " &
                        ", DECODE(tsd.external_right_image, 'TOP-WING-RIGHT', 'TopWingRight.jpg', 'RECTANGLE', 'Rectangle.jpg', 'BOTTOM-WING-RIGHT', 'BottomWingRight.jpg', 'WHITERECTANGLE', 'WhiteRectangle.jpg', 'BUS-WHEEL', 'BusWheel.png', NULL ) ext_right_image_url " &
                    " FROM " &
                        " transport_setup_details tsd " &
                    " WHERE " &
                        " tsd.tran_set_hdr_id = " & hfTranSetHdrId.Value &
                        " AND tsd.show_in_screen_flag='Y' " &
                    " ORDER BY " &
                        " tsd.row_seq " &
                        " , tsd.tran_set_dtl_id"

            cmd = New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()
            da.Fill(dt)

            tblDet = New HtmlTable()
            tblDet.CellPadding = 0
            tblDet.CellSpacing = 0
            tblOutLeftDet = New HtmlTable()
            tblOutLeftDet.CellPadding = 0
            tblOutLeftDet.CellSpacing = 0
            tblOutRightDet = New HtmlTable()
            tblOutRightDet.CellPadding = 0
            tblOutRightDet.CellSpacing = 0

            Dim tRow, tLeftRow, tRightRow As HtmlTableRow
            Dim tInnerRow, tOuterLeftRow, tOuterRightRow As HtmlTableRow
            Dim tInnerCell, LeftImageInnerCell, RightImageInnerCell As HtmlTableCell
            Dim tCell, tOuterLeftCell, tOuterRightCell As HtmlTableCell
            Dim tInnerTable, tOuterLeftTable, tOuterRightTable As HtmlTable

            For Each dtRow As DataRow In dt.Rows
                If prevRow = "" Or dtRow("row_seq").ToString <> prevRow Then
                    prevRow = dtRow("row_seq").ToString
                    tRow = New HtmlTableRow()
                    tRow.Attributes.Add("align", "center")
                    tRow.Attributes.Add("vertical-align", "top")
                    tblDet.Rows.Add(tRow)
                    tCell = New HtmlTableCell()
                    tRow.Controls.Add(tCell)
                    tInnerTable = New HtmlTable()
                    tInnerTable.CellPadding = 0
                    tInnerTable.CellSpacing = 0
                    tCell.Controls.Add(tInnerTable)
                    tInnerRow = New HtmlTableRow()
                    tInnerRow.Attributes.Add("align", "center")
                    tInnerTable.Rows.Add(tInnerRow)

                    tLeftRow = New HtmlTableRow()
                    tLeftRow.Attributes.Add("align", "right")
                    tLeftRow.Attributes.Add("vertical-align", "top ")
                    tblOutLeftDet.Rows.Add(tLeftRow)
                    tOuterLeftCell = New HtmlTableCell()
                    tLeftRow.Controls.Add(tOuterLeftCell)
                    tOuterLeftTable = New HtmlTable()
                    tOuterLeftTable.CellPadding = 0
                    tOuterLeftTable.CellSpacing = 0
                    tOuterLeftCell.Controls.Add(tOuterLeftTable)
                    tOuterLeftRow = New HtmlTableRow()
                    tOuterLeftRow.Attributes.Add("align", "right")
                    tOuterLeftTable.Rows.Add(tOuterLeftRow)

                    tRightRow = New HtmlTableRow()
                    tRightRow.Attributes.Add("align", "left")
                    tRightRow.Attributes.Add("vertical-align", "top")
                    tblOutRightDet.Rows.Add(tRightRow)
                    tOuterRightCell = New HtmlTableCell()
                    tRightRow.Controls.Add(tOuterRightCell)
                    tOuterRightTable = New HtmlTable()
                    tOuterRightTable.CellPadding = 0
                    tOuterRightTable.CellSpacing = 0
                    tOuterRightCell.Controls.Add(tOuterRightTable)
                    tOuterRightRow = New HtmlTableRow()
                    tOuterRightRow.Attributes.Add("align", "left")
                    tOuterRightTable.Rows.Add(tOuterRightRow)
                End If

                LeftImageInnerCell = New HtmlTableCell()
                If dtRow("ext_left_image_url").ToString() <> "" Then
                    Dim FlightImg As HtmlImage = New HtmlImage()
                    Dim bgWing As String = ""
                    If dtRow("external_image_width").ToString() <> "" Then
                        FlightImg.Width = dtRow("external_image_width").ToString()
                    Else
                        FlightImg.Width = dtRow("image_width").ToString()
                    End If
                    If dtRow("external_image_height").ToString() <> "" Then
                        FlightImg.Height = dtRow("external_image_height").ToString()
                    Else
                        FlightImg.Height = dtRow("image_height").ToString()
                    End If
                    FlightImg.Src = "~/Picture/" & dtRow("ext_left_image_url").ToString()
                    If dtRow("ext_left_image_url").ToString() = "Rectangle.jpg" Then
                        bgWing = "background-color: #DCDCDC"
                    End If
                    If dtRow("ext_left_image_url").ToString() <> "BottomWingLeft.jpg" Then
                        LeftImageInnerCell.Attributes.Add("style", "padding-top:" & dtRow("padding_top").ToString() & "px;padding-bottom:" & dtRow("padding_bottom").ToString() & "px;" & bgWing)
                    End If
                    LeftImageInnerCell.Controls.Add(FlightImg)
                    tOuterLeftRow.Cells.Add(LeftImageInnerCell)
                End If

                tInnerCell = New HtmlTableCell()
                If dtRow("image_url").ToString() <> "" Then
                    Dim FlightImg As HtmlImage = New HtmlImage()
                    FlightImg.Width = dtRow("image_width").ToString()
                    FlightImg.Height = dtRow("image_height").ToString()
                    FlightImg.Src = "~/Picture/" & dtRow("image_url").ToString()
                    tInnerCell.Attributes.Add("style", "padding-left:" & dtRow("padding_left").ToString() & "px;padding-right:" & dtRow("padding_right").ToString() & "px;padding-top:" & dtRow("padding_top").ToString() & "px;padding-bottom:" & dtRow("padding_bottom").ToString() & "px")
                    tInnerCell.Controls.Add(FlightImg)
                Else
                    Dim lblRowNum As Label = New Label()
                    If dtRow("image_type").ToString = "ROW-LABEL" Then
                        lblRowNum.Text = dtRow("seat_row").ToString
                    Else
                        lblRowNum.Text = dtRow("image_type").ToString
                    End If
                    lblRowNum.Width = dtRow("image_width").ToString()
                    lblRowNum.Height = dtRow("image_height").ToString()
                    tInnerCell.Attributes.Add("style", "padding-left:" & dtRow("padding_left").ToString() & "px;padding-right:" & dtRow("padding_right").ToString() & "px;padding-top:" & dtRow("padding_top").ToString() & "px;padding-bottom:" & dtRow("padding_bottom").ToString() & "px")
                    tInnerCell.Controls.Add(lblRowNum)
                End If
                tInnerRow.Cells.Add(tInnerCell)

                RightImageInnerCell = New HtmlTableCell()
                If dtRow("ext_right_image_url").ToString() <> "" Then
                    Dim cellCount As Int64  = tOuterRightRow.Cells.Count
                    Dim bgWing As String = ""
                    If cellCount <> 0 Then
                        For i = 0 To cellCount - 1
                            tOuterRightRow.Cells.RemoveAt(i)
                        Next
                    End If
                    Dim FlightImg As HtmlImage = New HtmlImage()
                    If dtRow("external_image_width").ToString() <> "" Then
                        FlightImg.Width = dtRow("external_image_width").ToString()
                    Else
                        FlightImg.Width = dtRow("image_width").ToString()
                    End If
                    If dtRow("external_image_height").ToString() <> "" Then
                        FlightImg.Height = dtRow("external_image_height").ToString()
                    Else
                        FlightImg.Height = dtRow("image_height").ToString()
                    End If
                    FlightImg.Src = "~/Picture/" & dtRow("ext_right_image_url").ToString()
                    If dtRow("ext_right_image_url").ToString() = "Rectangle.jpg" Then
                        bgWing = "background-color: #DCDCDC"
                    End If
                    If dtRow("ext_right_image_url").ToString() <> "BottomWingRight.jpg" Then
                        RightImageInnerCell.Attributes.Add("style", "padding-top:" & dtRow("padding_top").ToString() & "px;padding-bottom:" & dtRow("padding_bottom").ToString() & "px;" & bgWing)
                    End If
                    RightImageInnerCell.Controls.Add(FlightImg)
                    tOuterRightRow.Cells.Add(RightImageInnerCell)
                End If
            Next

            tdOutTblLeft.Controls.Add(tblOutLeftDet)
            tdInsTbls.Controls.Add(tblDet)
            tdOutTblRight.Controls.Add(tblOutRightDet)
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
End Class
