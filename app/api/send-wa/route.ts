import { NextResponse } from "next/server";

export async function GET() {

  try {

    // AMBIL API REPORT
    const api = await fetch(
      "https://job.mnn.biz.id:9080/trx/export?block=REPORT",
      {
        headers: {
          Authorization:
            "Bearer U2dzM1ZHa1lnTnAxWVVQS3FZMm5JR0VhVzlXMjRUeEZJZ3JobWJIM3xOQVM="
        }
      }
    );

    const json = await api.json();

    const data = json.data || [];

    // FORMAT TANGGAL
    const tanggal =
      new Date().toLocaleDateString(
        "id-ID",
        {
          day: "2-digit",
          month: "long",
          year: "numeric"
        }
      );

    // GROUP WA
    const groups = [
         "120363424787370851@g.us",
      "120363428206857503@g.us"
    ];

    const results = [];

    // GROUP DATA BERDASARKAN DISTRIBUTOR
    const groupedData: Record<string, any[]> = {};

    for (const item of data) {

      const branchName =
        item.BRANCHNAME ?? "UNKNOWN";

      if (!groupedData[branchName]) {
        groupedData[branchName] = [];
      }

      groupedData[branchName].push(item);

    }

    // LOOP PER DISTRIBUTOR
    for (const branchName in groupedData) {

      const salesData =
        groupedData[branchName];

      let detail = "";

      let allMentions: string[] = [];

      // LOOP PER SALES
      for (const item of salesData) {

        const getStatus = (value: number) =>
          value >= 50
            ? "✅"
            : "❌";

        const persenEC =
          Number(item.PERSENEC ?? 0);

        const statusEC =
          getStatus(persenEC);

        const persenCALL =
          Number(item.PERSENCALL ?? 0);

        const statusCALL =
          getStatus(persenCALL);

        // AMBIL NOMOR SALES
        let phone = "";

        if (item.SALESID === "175000001") {
          phone = "6285707756648";
        }
        else if (item.SALESID === "175000002") {
          phone = "6285645499427";
        }

        // mention text
        const mention =
          phone
            ? `@${phone}`
            : item.SALESNAME;

        // format mention whatsapp
        const mentions =
          phone
            ? [`${phone}@s.whatsapp.net`]
            : [];

        // GABUNG SEMUA MENTION
        allMentions.push(...mentions);

        // GABUNG MESSAGE
        detail +=
`${mention}
Capaian Salesman
Branch Name : ${item.BRANCHNAME ?? 0}
ID : ${item.SALESID ?? 0}
Name : ${item.SALESNAME ?? 0}
====================================
Total Call : ${item.TOTALCALL ?? 0}
Route : ${item.ROUTE ?? 0}
Non Route : ${item.NONROUTE ?? 0}
% Call : ${persenCALL.toFixed(2)}% ${statusCALL}
Monthly Act Call Route : ${Number(item.ACTUALROUTEBULAN || 0)}
Monthly Act Call Non Route : ${Number(item.ACTUALNONROUTEBULAN || 0)}
====================================
EC : ${item.TOTALEC ?? 0}
Non EC : ${item.TOTALNONEC ?? 0}
% EC : ${persenEC.toFixed(2)}% ${statusEC}
Daily Amount : Rp ${Number(item.TOTALAMOUNT ?? 0).toLocaleString("id-ID")}
Monthly Amount : Rp ${Number(item.TOTALAMOUNTBULAN ?? 0).toLocaleString("id-ID")}
====================================


`;

      }

      // FINAL MESSAGE PER DISTRIBUTOR
      const finalMessage =
`REPORT SALES ${branchName} ${tanggal} 

${detail}`;

      // KIRIM KE SEMUA GROUP
      for (const groupId of groups) {

        try {

          const response = await fetch(
            "http://localhost:3000/send/message",
            {
              method: "POST",

              headers: {
                "Content-Type":
                  "application/json",

                "X-Device-Id":
                  "6d360348-7213-4e20-8958-453b14843a00",

                Authorization:
                  "Basic " +
                  Buffer.from(
                    "user1:pass1"
                  ).toString("base64")
              },

              body: JSON.stringify({
                phone: groupId,
                message: finalMessage,
                mentions: allMentions
              })
            }
          );

          const text =
            await response.text();

          results.push({
            distributor: branchName,
            group: groupId,
            status: response.status,
            response: text
          });

        } catch (error: any) {

          results.push({
            distributor: branchName,
            group: groupId,
            error: error.message
          });

        }

      }

    }

    // RETURN
    return NextResponse.json({
      success: true,
      total_sales: data.length,
      total_distributor:
        Object.keys(groupedData).length,
      results
    });

  } catch (error: any) {

    return NextResponse.json({
      success: false,
      error: error.message
    });

  }

}