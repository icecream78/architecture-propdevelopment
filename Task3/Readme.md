1. С диаграммой контекста в нотации C4 можно ознакомиться по [ссылке](https://www.planttext.com?text=pPJFRjD04CRlVeebfrHgamidJaKj4WUG8bhEbPEuYINRQzbh2BSqb7yAQX0dn04aU04tn8hREEuhpBuHtwuDQfCuDoGKAT7kpixlcszcinyACn2HwnZ25ex5QlI34hgXXHpJ5QCPvPJLs07tX3KGxD0sUu7f6eRWFXESjRaGt6LTEx0wmkQUOToplOuJTItM5y8F7pIRWVcoqRD5Fsf7eHLqL29FD3hSRVgEwIdoNYYwZjrk7jpVQwcjvq-VD5qp55Q0hHE5DctF2Xg-Kccqh23aNbqbsuNQxn2ua1zfZjyfnN84zLZNjfmnUKQfFDFBJ8vPA-3-eVN2ShZlGbjjnpXw1RfRNpaeTf5uzO9YVQ6bFATS3Ya3wIsbO2xnYUNa3e_Y3RmIUF9e8EfTxl9JxZsCOAmfJENgNp1zHiP4lWThifwtQ1Oqd6jsh7LzeYa2Sgrg15LpN1aMVbJfG_TpXg2OBf4CkmXOJQwcOkUsxB3lcBss6RcbyFzPjc4yivnoWgfwJ3_fHYURqWA09JGaJEVD0Kh_p19A6bE60mqTojSQMAXCbJ3W5EpK7e2s6LOCweokaV12liFTH8wKSfIEPOg3T9VXEuQKb2urHeUayeqkMv_D2oYCePHfY-2DDksgpA0YCbMCd6n0w3jCcpH5KOaoIaclSAXwJclqjUWSSitmldHZj7NNa3vM_PGN6zl--FYuTLGwjkKTLDduJNinHMqVRhMig5irCyV496MPT-IetPc-EAHqLKX5_TK3lrR_HY2Umm8Xlp0uCVgPhJkmvKdz2mUs2zgtl2x-Vty3)

2. Доработанную диаграмму контейнеров PropDevelopment можно увидеть по из файла refactor-propdev-containers.txt

3. Список требований по взаимодействию с внешними интеграциями:

| №   | Требование     | Доп. комментарий |
| ---  | -------| ------------ |
| 1  | Защита внешнего канала через шифрование  | Взаимодействие с внешней системой происходит посредством защищенного HTTPS канала  |
| 2  | Защита внутреннего канала через шифрование   | Взаимодействие с БД, в которой хранятся чувствительные данные, защищено SSL и TLS  |
| 3  | Аутентификация  | Для аутентификации внешней системы во внутреннем контуре будет использоваться токен, который будет подкладываться в заголовки каждого запроса  |
| 4  | Авторизация  | Внешние системы не будут обладать какими-то правами в системе  |
| 5  | Шифрование  | Чувствительные данные по биометрии и гос. знакам должны быть надежно зашифрованы (как в бд, так и при отправке в систему)  |
| 6  | Ротация ключей шифрования  | Раз в квартал необходимо менять ключ шифрования данных  |


Процесс взаимодействия с внешними системами будет происходить в формате: попытка открыть шлагбаум через распознанный номер авто -> внешняя система -> webhook до propdevelopment с данными номера -> propdevelopment реагирует (делает необходимую проверку у себя) и отправляет команду на действие (открыть/сказать, что доступ запрещен). Для ручного открытия шлагбаума не будет шагов с webhook, а просто отправится команда.
Схожий процесс работы будет и для умного домофона.