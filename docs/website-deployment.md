# BuildHunter website

Edit the [Blog project](https://github.com/SoundBlaster/Blog/tree/main/Content/Projects/buildhunter)
and follow its [publication guide](https://github.com/SoundBlaster/Blog#readme).
The BuildHunter repository no longer uploads website files.

| Edit | Source in Blog |
| --- | --- |
| Landing page, header and footer | [BuildHunter.swift](https://github.com/SoundBlaster/Blog/blob/main/Sources/Blog/Projects/BuildHunter.swift) |
| Support and privacy in English and Russian | `Content/Projects/buildhunter/{support,privacy}.{en,ru}.md` |
| Styles, language switcher, screenshot and license | `Content/Projects/buildhunter/` |
| Brand and favicon | `Public/assets/buildhunter.png` |
| Routes and legacy icon alias | [Project.swift](https://github.com/SoundBlaster/Blog/blob/main/Sources/Blog/Projects/Project.swift) |

[Blog CI](https://github.com/SoundBlaster/Blog/actions/workflows/blog.yml) generates the site.
Check the [landing page](https://egormerkushev.ru/new-blog/buildhunter/), [support](https://egormerkushev.ru/new-blog/buildhunter/support/)
and [privacy policy](https://egormerkushev.ru/new-blog/buildhunter/privacy/) in staging. The project generator also
emits `/buildhunter/assets/icon.png` from the shared icon for existing links.

Keep the public [app page](https://egormerkushev.ru/buildhunter/), [support](https://egormerkushev.ru/buildhunter/support/) and
[privacy](https://egormerkushev.ru/buildhunter/privacy/) URLs stable during the domain migration.
The Blog workflow currently publishes to `/new-blog/`. Moving the production
root is a separate hosting operation. Retiring the old workflow leaves the
last published files in place.
