<div dir="rtl">

<div align="center">

# بهترین روش‌های DAX در Power BI

**الگوهای آماده‌ی DAX برای Power BI که حالت‌های خاص را از قبل پوشش می‌دهند:
مقدار خالی (BLANK)، اعداد منفی، اعداد بزرگ و گرد کردن.**

[![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)](https://learn.microsoft.com/dax/)
[![Works with](https://img.shields.io/badge/works%20with-Analysis%20Services%20%C2%B7%20Fabric-0078D4)](https://learn.microsoft.com/dax/dax-overview)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](#مشارکت)

[English](README.md) · **فارسی**

<img src="assets/social-preview.png" alt="بهترین روش‌های DAX: تبدیل ثانیه به فرمت ساعت hh:mm:ss در Power BI" width="820">

</div>

---

## از اینجا شروع کنید

**[۱۵ اصل مهم در DAX](guides/dax-best-practices.md)**: یک چک‌لیست با نمونه‌ی «قبل و بعد». هشت اصل برای درست بودن اعداد،
چهار اصل برای سرعت ویژوال‌ها (همراه با زمان اندازه‌گیری‌شده) و سه اصل برای خوانا بودن Measureها.

## الگوها

| الگو | چه مشکلی را حل می‌کند | تعداد روش |
|---|---|---|
| **زمان** | | |
| [**مقایسه با سال قبل**](patterns/year-over-year.md) | مقایسه‌ی درست وقتی ماه یا سال هنوز تمام نشده؛ جمع از ابتدای سال (YTD)؛ درصد رشد | ۳ |
| [**محاسبات زمانی با تقویم شمسی**](patterns/jalali-time-intelligence.md) | جمع از ابتدای ماه و سال شمسی، ماه قبل و سال قبل | ۲ |
| [**میانگین متحرک**](patterns/moving-average.md) | میانگین ۷ یا ۳۰ روزه، با پوشش روزهای بدون فروش و بازه‌های ناقص | ۲ |
| [**موجودی پایان دوره و آخرین مقدار**](patterns/last-known-value.md) | موجودی انبار، مانده حساب و تعداد نیرو: اعدادی که نباید روی زمان جمع شوند | ۲ |
| **جمع کل و رتبه‌بندی** | | |
| [**درصد از کل**](patterns/percent-of-total.md) | سهم از کل، از موارد انتخاب‌شده یا از سطح بالاتر؛ و اینکه چرا گاهی همه‌ی ردیف‌ها ۱۰۰٪ می‌شوند | ۳ |
| [**جمع کل درست**](patterns/totals-that-add-up.md) | جمع کل چه وقت غلط است، چه وقت درست است و چطور اصلاح می‌شود | ۳ |
| [**رتبه‌بندی و Top N همراه با «سایر»**](patterns/top-n-and-others.md) | رتبه با پوشش مقادیر مساوی و خالی؛ نمودار Top N که جمع کل را حفظ می‌کند | ۲ |
| **مشتریان** | | |
| [**مشتری جدید و بازگشتی**](patterns/new-and-returning-customers.md) | اولین خرید از کل مجموعه، یا اولین خرید از دسته‌ی انتخاب‌شده | ۲ |
| **متن و برچسب** | | |
| [**عنوان پویا**](patterns/dynamic-titles.md) | نمایش موارد انتخاب‌شده، بازه‌ی تاریخ و آخرین تاریخ داده در عنوان | ۳ |
| [**تبدیل مدت زمان به hh:mm:ss**](patterns/duration-to-time-format.md) | نمایش ثانیه یا دقیقه به شکل `hh:mm:ss` یا `d:hh:mm:ss`، حتی برای مدت‌های بیشتر از ۲۴ ساعت | ۳ |

الگوی دیگری در نظر دارید؟ [آن را پیشنهاد دهید](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues/new).

> توضیحات و کدهای هر الگو به زبان انگلیسی است.

## چرا این الگوها؟

خیلی از فرمول‌های DAX که در اینترنت پیدا می‌شوند روی عدد نمونه درست کار می‌کنند ولی در گزارش واقعی خطا می‌دهند. همه‌ی الگوهای این مخزن:

- **مقدار خالی را خالی برمی‌گردانند** تا ردیف‌های بدون داده در ویژوال‌ها نمایش داده نشوند؛
- **حالت‌های خاص را پوشش می‌دهند**: دوره‌های ناتمام، مقادیر مساوی، ردیف جمع کل، اعداد منفی و خطای گرد کردن؛
- **می‌گویند کدام روش را انتخاب کنید** و محدودیت هر روش چیست؛
- **تست شده‌اند**: کدهای صفحه‌ها روی یک [مدل نمونه](tests) اجرا می‌شوند و جدول‌های نتیجه از همین اجراها آمده‌اند؛
- **مرتب و توضیح‌دار نوشته شده‌اند** تا در Power BI Desktop راحت خوانده شوند.

## نمونه: تبدیل ثانیه به ساعت

نمایش مدت زمان (بر حسب ثانیه) به شکل `hh:mm:ss`، بدون محدودیت ۲۴ ساعت
([الگوی کامل و دو روش دیگر](patterns/duration-to-time-format.md)):

<div dir="ltr">

```dax
Duration as Text =
VAR InputSeconds = [Duration in Seconds]    -- replace with your measure
VAR TotalSeconds = ROUND ( InputSeconds, 0 )
VAR AbsSeconds   = ABS ( TotalSeconds )
VAR HoursPart    = QUOTIENT ( AbsSeconds, 3600 )
VAR MinutesPart  = QUOTIENT ( MOD ( AbsSeconds, 3600 ), 60 )
VAR SecondsPart  = MOD ( AbsSeconds, 60 )
RETURN
    IF (
        NOT ISBLANK ( InputSeconds ),
        IF ( TotalSeconds < 0, "-" )
            & FORMAT ( HoursPart, "00" ) & ":"
            & FORMAT ( MinutesPart, "00" ) & ":"
            & FORMAT ( SecondsPart, "00" )
    )
```

</div>

| ورودی (ثانیه) | خروجی |
|---|---|
| `45` | `00:00:45` |
| `90061` | `25:01:01` |
| `360000` | `100:00:00` |
| `-75` | `-00:01:15` |
| خالی | خالی |

## نحوه‌ی استفاده

۱. صفحه‌ی الگو را باز کنید و روش مناسب را انتخاب کنید. هر صفحه با جدول *Which method should I use?* شروع می‌شود.

۲. در Power BI Desktop از مسیر **Home ← New measure** یک Measure جدید بسازید و کد را در آن قرار دهید.

۳. نام Measure نمونه (مثلاً `[Duration in Seconds]`) را با Measure یا ستون خودتان جایگزین کنید.

این الگوها با DAX استاندارد نوشته شده‌اند و در مدل‌های Tabular در Analysis Services و Semantic Modelهای Microsoft Fabric هم کار می‌کنند.

## مشارکت

اصلاحات، حالت‌های خاص جدید و الگوهای تازه با کمال میل پذیرفته می‌شوند.

- **ایرادی پیدا کردید؟** یک [Issue](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues) ثبت کنید و مقدار ورودی، خروجی‌ای که گرفتید و خروجی مورد انتظار را بنویسید.
- **می‌خواهید الگوی جدیدی اضافه کنید؟** یک فایل Markdown در پوشه‌ی [`patterns/`](patterns) با همان ساختار بقیه‌ی الگوها بسازید و یک ردیف به جدول [الگوها](#الگوها) اضافه کنید. روش اجرای تست‌ها در [README انگلیسی](README.md#contributing) آمده است.

## سازنده

**Mostafa Tabiefar**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Mostafa%20Tabiefar-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/mostafa-tabiefar)
[![GitHub](https://img.shields.io/badge/GitHub-MostafaTabiefar-181717?logo=github)](https://github.com/MostafaTabiefar)

اگر این الگوها به کارتان آمد، با دادن ⭐ به این مخزن کمک کنید تا توسعه‌دهندگان دیگر Power BI هم آن را پیدا کنند.

## مجوز

این پروژه تحت [مجوز MIT](LICENSE) منتشر شده است.

</div>
